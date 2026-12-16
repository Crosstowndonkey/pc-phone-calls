# Switchhook

**Your mobile's phone calls, on your Linux PC.** Make and take calls from your
own number using your PC's headset and microphone. The PC acts like a car
hands-free kit: the phone still makes the call, the sound goes through the PC.
Works over Bluetooth, with no account, no cloud and no app on the phone.

![Switchhook ready, ringing and in a call](docs/screenshot.png)

(A *switch hook* is the button under an old telephone's handset: lifting off it
answers, putting the handset back hangs up.)

Made for Manjaro / Arch with KDE Plasma and PipeWire 1.4 or newer.
Tested with an iPhone 13. Samsung / Android phones use the same Bluetooth
hands-free standard and should work the same way, but that is untested.
Reports from other phones, desktops and distros are very welcome in the
[issues](https://github.com/Crosstowndonkey/switchhook/issues).

## What it does

- A small window: keypad, Call, Answer, Decline and Hang up.
- **Light and dark**, following your desktop's setting.
- **Stays open during the call**, with a timer and who you're talking to.
- **Key tones** for "press 1 for accounts" phone menus.
- **Incoming calls** pop the window up, showing the caller's number, or their
  name if they're in your contacts.
- **Your phone's contacts** (optional): copied from the phone over Bluetooth,
  searchable in a Contacts window; double-click one to call. Your own extra
  list can be added from the same window.
- **Mic test** button: shows how loud your voice is.
- **Hold, swap and conference calls:** put a call on hold, add a second call,
  switch between two, or join them together.
- **Call volume** slider.
- **Noise removal for your voice** (optional): fans, keyboard and background
  noise are cleaned off your microphone before the other person hears it.
- **System tray icon** that shows it's running and changes with the call state.
- Clicking a **phone-number link** on a web page fills the number in.
- Everything is also available as **terminal commands**.

## Install

Downloads are on the [latest release](https://github.com/Crosstowndonkey/switchhook/releases/latest)
page.

### Arch / Manjaro: the package

Download the file ending in `.pkg.tar.zst`, then in the folder it's in:

```
sudo pacman -U switchhook-*-any.pkg.tar.zst
systemctl --user restart wireplumber
```

Then carry on from step 3 below. Switchhook starts at your next login, or open
it from the app menu. Remove it with `sudo pacman -R switchhook`.

For noise removal with the package, install `noise-suppression-for-voice`,
then run `systemctl --user enable --now filter-chain` and
`systemctl --user restart filter-chain`.

If you installed with `install.sh` before, run that folder's `./uninstall.sh`
first, or the old copy is used (or keeps running) alongside the package.

### Upgrading from "PC phone calls" (version 1)

It was renamed to Switchhook in 2.0, and the command `phone` is now
`switchhook`. Click **Quit** on the old window, then install as above (the
package replaces the old package; `install.sh` removes the old files). Your
contacts and settings are moved to `~/.config/switchhook/` the first time it
runs. If you pinned **Phone** to your taskbar, pin **Switchhook** instead, and
if another program used the "Phone clean mic", pick "Switchhook clean mic".

### Other distros, or without sudo: the folder

This is untested outside Manjaro. It needs PipeWire 1.4 or newer, and the
package names the script suggests are Arch ones.

1. Download the `.tar.gz` from the release page and unpack it (or clone this
   repository), open a terminal in the folder and run:

   ```
   ./install.sh
   ```

   It needs no sudo. If something is missing it tells you what to install.

2. Restart the audio service (sound cuts out for a second or two):

   ```
   systemctl --user restart wireplumber
   ```

3. Turn Bluetooth on on the PC (system tray icon).

4. Pair the phone.

   - **Samsung:** open Settings > Connections > Bluetooth and leave that
     screen open. On the PC: System Settings > Bluetooth > Add New Device,
     pick the phone, confirm the code on both. Then on the phone tap the cog
     next to the PC's name and make sure "Calls" is switched on.
   - **iPhone:** the same, from Settings > Bluetooth (there is no Calls
     switch).

5. Check it worked:

   ```
   switchhook status
   ```

   It should say "Phone connected".

## Updating

Nothing tells you about new versions by itself. To hear about them, use
**Watch > Custom > Releases** at the top of the GitHub page.

| How you installed | How to update |
| --- | --- |
| Cloned this repository | In that folder: `git pull && ./install.sh` |
| The `.tar.gz` download | Download the new one, unpack it and run `./install.sh` |
| The `.pkg.tar.zst` package | Download the new one and `sudo pacman -U` it |

Then click **Quit** at the bottom of the window and open Switchhook again.

## Using it

### Making a call

Open **Switchhook** from the app menu, type a number or contact name (or click the
keypad) and press **Call**. The window stays open during the call:

- **Hang up** ends the call.
- The keypad and the number keys send key tones, for "press 1 for accounts"
  phone menus.
- Keypad clicks and number keys play the classic two-note phone tone for that
  key on the PC.
- The **Call volume** slider sets how loud the other person is (0 to 15). It
  is the phone's own call volume, so the phone's volume buttons move it too,
  and the phone remembers it for the next call.

Closing the window does not end the call.

### Hold, second calls and conference calls

During a call, a row of small buttons appears under Hang up:

| Button | What it does |
| --- | --- |
| **Hold** / **Resume** | Puts the call on hold, or takes it off hold |
| **Add call** | Asks for a second number and rings it; the first call waits on hold |
| **Swap** | With one call active and one on hold, switches which one you're talking to |
| **Merge** | Joins the active call and the held call into one conference call |

- If someone rings while you're on a call, **Answer** puts your current call
  on hold and picks up the new one. **Decline** turns the new one down and
  leaves you on your call.
- With one call active and one on hold, **Hang up** ends only the one you're
  talking to. Press **Resume** to go back to the other.
- In a conference, **Hang up** ends it for everyone.

Whether hold and conference work depends on your phone and your mobile
plan: the PC only asks the phone to do it.

### Clean up my voice (noise removal)

Optional. It adds a virtual microphone called **Switchhook clean mic**: your normal
microphone with background noise (fans, keyboard, traffic) and low rumble
removed. With **Clean up my voice** switched on, that is what the other person
hears. Switch it off during a call to compare; the choice is remembered.

To set it up:

```
sudo pacman -S noise-suppression-for-voice
./install.sh
```

- The noise removal is [RNNoise](https://github.com/werman/noise-suppression-for-voice),
  the same kind OBS offers.
- It uses your default microphone. Don't make "Switchhook clean mic" itself the
  default microphone.
- Other programs (Discord, OBS, a browser) can pick "Switchhook clean mic" as
  their microphone too.
- It only cleans; it doesn't make you louder. A phone line also carries less
  detail than a headset, so expect "clear", not "studio".
- To tune it, edit
  `~/.config/pipewire/filter-chain.conf.d/switchhook-clean-mic.conf` (the comments
  explain the numbers), then run `systemctl --user restart filter-chain`.
  "VAD Threshold" is 0 by default (clean, but never mute). Raise it to 30-50
  for dead-silent gaps between sentences, at the risk of clipped soft words.
  "Dry Mix" blends a little of the untouched microphone back in (0.15 by
  default): lower it for less background noise, raise it if your voice
  sounds processed.
- Terminal: `switchhook clean on` / `switchhook clean off`.

### Incoming calls

Switchhook starts hidden when you log in and waits. When the phone rings, the
window pops up showing who is calling (the contact's name if the number is in
your contacts), with **Answer** and **Decline**. A call you didn't pick up stays on the window as "Missed call".

### The tray icon

While Switchhook is running, its icon sits in the system tray (bottom right, next
to the clock; it may be under the little arrow). Click it to show or hide the
window. The icon changes when a call is ringing, during a call, and when no
phone is connected.

Closing the window only hides it. **Quit** at the bottom stops it until you
open Switchhook again or log in again. To stop it starting at login, delete
`~/.config/autostart/switchhook-watch.desktop`.

Right-clicking the app menu launcher also offers "Answer call" and "Hang up".

### Terminal

| Command | What it does |
| --- | --- |
| `switchhook` | Opens the window |
| `switchhook dial 0412345678` | Dials straight away (a contact name works too) |
| `switchhook answer` | Answers the ringing call |
| `switchhook hangup` | Ends all calls |
| `switchhook hold` | Puts the call on hold, or takes it off hold |
| `switchhook swap` | Switches between the active call and the held one |
| `switchhook merge` | Joins both calls into a conference call |
| `switchhook tones 1` | Presses keys during a call |
| `switchhook clean on` / `off` | Turns noise removal for your voice on or off |
| `switchhook sync` | Copies the phone's contacts to the PC |
| `switchhook mictest` | Talk for 8 seconds; shows how loud you are on the normal mic and the clean mic |
| `switchhook watch` | Starts hidden and waits for calls |
| `switchhook status` | Shows the connected phone and any calls |

### Other things

- **Web pages:** clicking a phone-number link opens the window with the
  number filled in. Nothing dials until you press Call.
- **Contacts:** press **Contacts** in the window. Type to search by
  name or number; double-click a contact (or select it and press Call) to
  ring it. You can also type a contact's name in the number box.
  - **Your phone's contacts:** install `bluez-obex` once
    (`sudo pacman -S bluez-obex`), then press **Sync from phone**. On an
    iPhone, first turn on Settings > Bluetooth > (i) next to the PC >
    **Sync Contacts** (Android: allow contact sharing when the phone asks).
    After that the copy is refreshed by itself once a day while the phone is
    connected. It's a one-way copy: nothing on the phone is changed.
  - **Your own list:** **Edit my own list** opens
    `~/.config/switchhook/contacts.txt` in the text editor; add lines like
    `mum = 0412 345 678`. If a name is in both, your list wins.
- **Mic test:** press **Mic test** and talk for 8 seconds; it shows how loud
  you are on the normal microphone and the clean mic.
- **Calls started on the phone itself:** on the call screen tap the Bluetooth
  button (Samsung) or the audio button (iPhone) and pick the PC.

![The Contacts window](docs/contacts.png)

## If something is off

- **"No phone connected":** the phone isn't connected over Bluetooth.
- **Sync from phone says the phone would not share its contacts:** on an
  iPhone turn on Sync Contacts (Settings > Bluetooth > (i) next to the PC),
  then press Sync from phone again.
- **No sound in a call:** while the call is up, open the volume widget in the
  tray. The phone shows as an extra playback and recording stream; point them
  at your headset and your microphone.
- **"Clean up my voice (not set up)":** the RNNoise plugin isn't installed or
  the filter isn't running. See "Clean up my voice" above; check with
  `systemctl --user status filter-chain`.
- **The other person is too quiet:** move the Call volume slider up, or press
  volume up on the phone during the call.
- **"Phone connected" never shows on a Samsung:** check the "Calls" switch
  from step 4, then turn the phone's Bluetooth off and on again.
- **Every call goes to the PC when you don't want it to:** on a Samsung,
  switch "Calls" off for the PC (step 4) or tap the Bluetooth button during
  the call. On an iPhone: Settings > Accessibility > Touch > Call Audio
  Routing.

## Remove

If you installed the package: `sudo pacman -R switchhook`. If you used
`install.sh`:

```
./uninstall.sh
```

Your own contacts file is kept; the copy of the phone's contacts is removed.

## What it installs

With `install.sh`, everything goes inside your home folder (the package puts
the same files under `/usr` and `/etc` instead):

| File | What it is |
| --- | --- |
| `~/.local/bin/switchhook` | The program |
| `~/.local/share/applications/switchhook.desktop` | The app menu entry |
| `~/.config/autostart/switchhook-watch.desktop` | Starts it hidden at login |
| `~/.config/wireplumber/wireplumber.conf.d/50-switchhook.conf` | Turns on hands-free mode |
| `~/.config/switchhook/contacts.txt` | Your own contacts (optional) |
| `~/.config/switchhook/phone-book.json` | The copy of the phone's contacts (made by Sync) |
| `~/.config/switchhook/settings.json` | The window's switches (made when you first change one) |
| `~/.config/pipewire/filter-chain.conf.d/switchhook-clean-mic.conf` | The noise-removing microphone (only with the RNNoise plugin) |

## Working on it

The whole program is one Python file, [`switchhook`](switchhook). You don't
need a phone to change it:

```
tests/demo.sh ringing      # the window against a pretend phone (also: idle, none, call, two)
dbus-run-session -- python3 -m unittest discover tests
```

`SWITCHHOOK_THEME=light` or `dark` overrides the desktop's setting.
`packaging/build.sh` builds the release files from the last commit, and
`packaging/aur/release.sh` prepares the AUR package from a GitHub release.

## Licence

MIT - see [LICENSE](LICENSE).
