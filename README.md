# DeckDJ

**DJ software for Steam Deck. Your mix is in your hands!**

DeckDJ turns a Steam Deck into a two-deck DJ controller and mixer. You play
the whole set with the buttons, sticks and triggers — no touchscreen, no
mouse, no extra hardware.

DeckDJ is free (freeware). Version 0.9 is a beta.

## Features

- Two decks with automatic track analysis in the background: BPM, beat grid,
  musical key and loudness. Results are cached, so a track is analyzed once.
- SYNC, quantized start, tempo, pitch bend, KEY LOCK, key shift and key sync.
- Mixer: channel faders, crossfader with TRANSFORM, 3-band EQ with kills,
  filter, automatic gain.
- Loops (also backward), beat jump, four hot cues per deck, auto cue on the
  first sound, the first downbeat or the first kick.
- Beat-synced effects (echo, reverb, flanger, phaser, roll, brake and more)
  and a sampler.
- VINYL mode for scratching, with SLIP.
- Headphone cue (PHONES): split cue on one jack, Deck speaker + headphones,
  Bluetooth + headphones, or two outputs such as a USB audio interface.
- Mix recording to WAV.
- Waveform view of both decks with phrase markers.
- Track browser: sort by BPM, key, artist or how well a track fits the deck
  on air; tempo filter; played tracks marked; your own track order.
- Formats: MP3, FLAC, WAV, OGG, AIFF.
- Works offline. No account, no ads.

## Requirements

- Steam Deck (LCD or OLED)
- SteamOS, kept up to date
- Desktop Mode (DeckDJ does not work in Game Mode)
- About 20 MB of free space, plus room for the track analysis cache

## Install

1. Switch the Steam Deck to Desktop Mode: Steam button → Power → Switch to
   Desktop.
2. Open Konsole: application menu (bottom left) → System → Konsole.
3. Paste this line and press Enter:

   ```
   curl -fsSL https://raw.githubusercontent.com/Deckdj/DeckDJ/main/install.sh | bash
   ```

4. Start DeckDJ from the application menu → Multimedia → DeckDJ.

No sudo or password is needed. DeckDJ installs for your user only:
the program goes to `~/Applications/DeckDJ.AppImage`, the menu entry and the
icon to `~/.local/share`.

To install a file you downloaded yourself from the
[Releases](https://github.com/Deckdj/DeckDJ/releases) page:

```
bash install.sh DeckDJ-0.9.0-x86_64.AppImage
```

## Update

Run the install command again. Settings, the analysis cache and your edits
(beat grids, cue points, hot cues) are kept.

## Uninstall

Remove the program, keep settings and the analysis cache (for a later
reinstall):

```
curl -fsSL https://raw.githubusercontent.com/Deckdj/DeckDJ/main/install.sh | bash -s -- --remove
```

Remove everything, including settings and the analysis cache (asks you to
type `yes`):

```
curl -fsSL https://raw.githubusercontent.com/Deckdj/DeckDJ/main/install.sh | bash -s -- --purge
```

Or remove by hand:

| What | Where |
|---|---|
| Program | `~/Applications/DeckDJ.AppImage` |
| Menu entry | `~/.local/share/applications/deckdj.desktop` |
| Icon | `~/.local/share/icons/hicolor/256x256/apps/deckdj.png` |
| Settings, set history, track order | `~/.config/DeckDJ` |
| Analysis cache | `~/.local/share/DeckDJ` |

Your mix recordings in `~/Music/DeckDJ Recordings` are never deleted by the
uninstaller. Delete them by hand if you do not need them.

## First start

1. Press **View (⧉)** to open the Browser. Click **Folder…** (the right
   touchpad works as a mouse) and choose your music folder. DeckDJ analyzes
   the tracks in the background.
2. Select a track with the left stick. **L1** loads it to deck A, **R1** to
   deck B. Press **View (⧉)** again to close the Browser.
3. Press **≡** at any time to see all controls.

## Controls at a glance

| Control | Action |
|---|---|
| L1 / R1 | PLAY / PAUSE deck A / B (hold — STOP) |
| L2 / R2 | CUE (hold — CUE PREVIEW) |
| Left / right stick ↕ | Channel fader of deck A / B |
| Left / right stick ↔ | Pitch bend (paused — search) |
| D-pad ← → | Crossfader |
| X | SYNC |
| A / B | AUTO LOOP on deck A / B |
| L5 / R5 (hold) | Mixer layer: EQ, filter, tempo, key |
| L4 / R4 (hold) | Effects, loops and sampler |
| L4+L5 / R4+R5 (hold) | Hot cues |
| View (⧉) | Browser |
| ≡ | All controls |

The Steam and ··· buttons stay with Steam (volume, brightness).

## Report a bug

Open [Issues](https://github.com/Deckdj/DeckDJ/issues) → **New issue** →
**Bug report** and fill in the form. You need a free GitHub account.

A log helps a lot. Start DeckDJ from Konsole like this, repeat the problem,
close DeckDJ and attach the file `deckdj-log.txt` from your home folder:

```
~/Applications/DeckDJ.AppImage 2>&1 | tee ~/deckdj-log.txt
```

The DeckDJ version is shown in the window title.

## License

DeckDJ is free software with closed source code. See
[LICENSE.txt](LICENSE.txt).

DeckDJ includes libraries by other authors (BASS, SDL2, GTK2 and others)
under their own licenses. The list is in `THIRD_PARTY.txt`, attached to each
release; the full texts are inside the AppImage
(`usr/share/doc/DeckDJ`).

Steam and Steam Deck are trademarks of Valve Corporation. DeckDJ is not
affiliated with or endorsed by Valve.
