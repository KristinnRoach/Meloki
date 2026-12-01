# Meloki & QuickKeyz

[![CI](https://github.com/KristinnRoach/Meloki/actions/workflows/ci.yml/badge.svg)](https://github.com/KristinnRoach/Meloki/actions/workflows/ci.yml)

Two macOS menu bar music apps built on shared core modules:

## Meloki
Turns your typing into music.

- **Song mode**: each key press, in any app, plays the next part of a MIDI song you choose.
- **Generative mode**: each key press, in any app, plays the next note of a melody Meloki makes up.
- **Free mode**: play notes directly on your keyboard with selectable keymaps (Major, Minor, Pentatonic, Chromatic, Piano) and ↓ / ↑ octave shift.

Turn Meloki on or off from the menu bar or with ⌃⌥M (change it in Settings). Esc always turns it off.

## QuickKeyz
A lightweight musician utility that keeps a piano keyboard ready at your fingertips from any app.

- **Keymaps**: pick from Major (default), Minor, Pentatonic, Chromatic, or Piano layouts in the menu, and use ↓ / ↑ to shift octaves.
- Toggle from the menu bar or with ⌃⌥K (change it in Settings). Esc or switching focus turns it off.
- Needs **no Input Monitoring permission**.

## What plays

- **Songs** (Meloki): import MIDI files and choose what each key plays: the next note of one track, the next note across all tracks, or the next beat.
- **Volume**: set in the menu, separate from the system volume.
- **Sounds**: the 128 built-in General MIDI instruments, or your own SoundFonts (`.sf2`, `.dls`).

## Privacy

Meloki's song and generative modes need the Input Monitoring permission to notice key presses in other apps. Meloki only listens: it never changes or blocks your typing. QuickKeyz does not use Input Monitoring. Neither app has network access.

## Status

Early development; requires macOS 26. See the [roadmap](ROADMAP.md), or [build them yourself](docs/development.md).
