# Meloki

[![CI](https://github.com/KristinnRoach/Meloki/actions/workflows/ci.yml/badge.svg)](https://github.com/KristinnRoach/Meloki/actions/workflows/ci.yml)

A macOS menu bar app that turns your typing into music.

- **Song mode**: each key press, in any app, plays the next part of a MIDI song you choose.
- **Generative mode**: each key press, in any app, plays the next note of a melody Meloki makes up.
- **Free mode**: the keyboard becomes a piano. The middle letter row plays the white keys, the row above plays the black keys, and Z and X change the octave.

Turn Meloki on or off from the menu bar or with ⌃⌥M (change it in Settings). Esc always turns it off.

## What plays

- **Songs**: import MIDI files and choose what each key plays: the next note of one track, the next note across all tracks, or the next beat.
- **Volume**: set in the menu, separate from the system volume.
- **Sounds**: the 128 built-in General MIDI instruments, or your own SoundFonts (`.sf2`, `.dls`).

## Privacy

Song and generative mode need the Input Monitoring permission to notice key presses in other apps. Meloki only listens: it never changes or blocks your typing, and has no network access.

## Status

Early development; requires macOS 26. See the [roadmap](ROADMAP.md), or [build it yourself](docs/development.md).
