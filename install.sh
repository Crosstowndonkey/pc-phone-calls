#!/bin/bash
# Installs Switchhook for the current user. No sudo needed.
# Safe to run again. To remove everything, run ./uninstall.sh
set -e
cd "$(dirname "$0")"

echo "Checking what is needed..."
missing=""
python3 -c "import dbus" 2>/dev/null || missing="$missing python-dbus"
python3 -c "import tkinter" 2>/dev/null || missing="$missing tk"
python3 -c "import gi" 2>/dev/null || missing="$missing python-gobject"
command -v notify-send >/dev/null || missing="$missing libnotify"
command -v wireplumber >/dev/null || missing="$missing wireplumber pipewire-audio"
if [ -n "$missing" ]; then
    echo "Please install these first, then run this again:"
    echo "    sudo pacman -S$missing"
    echo "(Those are the Arch names; other distros call some of them differently.)"
    exit 1
fi
version=$(pipewire --version | grep -o '[0-9]\+\.[0-9]\+' | head -1)
if [ "$(printf '%s\n' 1.4 "$version" | sort -V | head -1)" != "1.4" ]; then
    echo "PipeWire $version is too old (1.4 or newer is needed). Update the system first."
    exit 1
fi

# Version 1 was called "PC phone calls" and its command was "phone". Take its
# files away, so there aren't two programs waiting for the same calls. Your
# contacts and settings are kept: Switchhook moves them when it first runs.
if grep -q 'org.pipewire.Telephony' ~/.local/bin/phone 2>/dev/null; then
    echo "Removing the old \"Phone\" version..."
    rm -f ~/.local/bin/phone
    rm -f ~/.local/share/applications/phone-dial.desktop
    rm -f ~/.config/autostart/phone-watch.desktop
    rm -f ~/.config/wireplumber/wireplumber.conf.d/50-phone-calls.conf
    rm -f ~/.config/pipewire/filter-chain.conf.d/phone-clean-mic.conf
fi

mkdir -p ~/.local/bin ~/.local/share/applications ~/.config/wireplumber/wireplumber.conf.d
cp -f switchhook ~/.local/bin/switchhook
chmod +x ~/.local/bin/switchhook
cp -f 50-switchhook.conf ~/.config/wireplumber/wireplumber.conf.d/50-switchhook.conf

cat > ~/.local/share/applications/switchhook.desktop <<DESKTOP
[Desktop Entry]
Type=Application
Name=Switchhook
GenericName=Phone
Comment=Make and take your mobile's calls on this computer
Exec=$HOME/.local/bin/switchhook ask %u
Icon=call-start
Categories=Network;Telephony;
Keywords=call;dial;bluetooth;handsfree;
MimeType=x-scheme-handler/tel;
StartupWMClass=Switchhook
Actions=Answer;Hangup;

[Desktop Action Answer]
Name=Answer call
Icon=call-start
Exec=$HOME/.local/bin/switchhook answer

[Desktop Action Hangup]
Name=Hang up
Icon=call-stop
Exec=$HOME/.local/bin/switchhook hangup
DESKTOP

# Start hidden at login, so the window pops up when the phone rings.
mkdir -p ~/.config/autostart
cat > ~/.config/autostart/switchhook-watch.desktop <<DESKTOP
[Desktop Entry]
Type=Application
Name=Switchhook (wait for calls)
Comment=Pops up Switchhook when the Bluetooth-connected phone rings
Exec=$HOME/.local/bin/switchhook watch
Icon=call-start
DESKTOP

# Optional: the noise-removing microphone behind "Clean up my voice".
# It needs the RNNoise plugin; without it everything else still works.
if [ -e /usr/lib/ladspa/librnnoise_ladspa.so ]; then
    mkdir -p ~/.config/pipewire/filter-chain.conf.d
    cp -f switchhook-clean-mic.conf ~/.config/pipewire/filter-chain.conf.d/switchhook-clean-mic.conf
    systemctl --user enable filter-chain.service >/dev/null 2>&1 || true
    systemctl --user restart filter-chain.service || true
    clean_mic=yes
else
    clean_mic=no
fi

mkdir -p ~/.config/switchhook
if [ ! -f ~/.config/switchhook/contacts.txt ] && [ ! -f ~/.config/phone-contacts.txt ]; then
    printf '# One contact per line:  name = number\n# Example:\n# mum = 0412 345 678\n' > ~/.config/switchhook/contacts.txt
fi

update-desktop-database ~/.local/share/applications 2>/dev/null || true
xdg-mime default switchhook.desktop x-scheme-handler/tel 2>/dev/null || true

echo
echo "Installed. Two things left:"
echo "  1. Restart the audio service (sound cuts out for a second or two):"
echo "         systemctl --user restart wireplumber"
echo "  2. Pair your phone over Bluetooth - see README.md"
if ! [ -e /usr/share/dbus-1/services/org.bluez.obex.service ]; then
    echo
    echo "Optional - your phone's contacts in Switchhook (Contacts > Sync from phone):"
    echo "         sudo pacman -S bluez-obex"
fi
if [ "$clean_mic" = no ]; then
    echo
    echo "Optional - noise removal for your voice (\"Clean up my voice\" in the window):"
    echo "         sudo pacman -S noise-suppression-for-voice"
    echo "     then run ./install.sh again."
fi
