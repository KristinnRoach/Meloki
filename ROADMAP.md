# Roadmap

Status overview only: one line per item, no implementation details.

## Done
- [x] Scaffold: menu bar app shell, MelokiKit package, build/test/run via `make`
- [x] On/off: menu toggle + global hotkey (default ⌃⌥M), remembered across launches
- [x] Key listening: listen-only event tap + Input Monitoring permission flow
- [x] Sound: built-in General MIDI instruments + load `.sf2`, instrument picker
- [x] Song: load MIDI file → steps; typing modes to compare: next note/chord (one track), next onset (all tracks), next beat
- [x] Free mode: hotkey shows minimal indicator that takes focus; keys play notes (piano layout on letter rows, Z/X octave); Esc/hotkey exits
- [x] Settings window: hotkeys and launch at login

## Next
- [ ] Try the MVP live: permission prompt, typing modes, free mode focus, settings window

## Later
- [ ] Pick default typing mode after user testing
- [ ] Share with friends (zip build; notarize if worth $99/yr)
- [ ] Mac App Store release (Apple Distribution signing, final bundle ID)

