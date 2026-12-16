#!/bin/bash
# Removes everything install.sh added (your contacts file is kept).
rm -f ~/.local/bin/switchhook
rm -f ~/.local/share/applications/switchhook.desktop
rm -f ~/.config/autostart/switchhook-watch.desktop
rm -f ~/.config/switchhook/settings.json
rm -f ~/.config/switchhook/phone-book.json   # the copy of the phone's contacts
if [ -f ~/.config/pipewire/filter-chain.conf.d/switchhook-clean-mic.conf ]; then
    rm -f ~/.config/pipewire/filter-chain.conf.d/switchhook-clean-mic.conf
    # Stop the filter service if the clean mic was the only thing using it.
    if [ -z "$(ls -A ~/.config/pipewire/filter-chain.conf.d 2>/dev/null)" ]; then
        systemctl --user disable --now filter-chain.service >/dev/null 2>&1 || true
    else
        systemctl --user restart filter-chain.service || true
    fi
fi
rm -f ~/.config/wireplumber/wireplumber.conf.d/50-switchhook.conf
update-desktop-database ~/.local/share/applications 2>/dev/null || true
echo "Removed. Restart the audio service to finish:  systemctl --user restart wireplumber"
echo "Your contacts are still in ~/.config/switchhook/contacts.txt"
