# Roadmap

Status overview only: one line per item, no implementation details.

## Done
- [x] Scaffold: menu bar app shell, MelokiKit package, build/test/run via `make`
- [x] On/off: menu toggle + global hotkey (default ⌃⌥M), Esc turns off, remembered across launches
- [x] Modes: song or free, last one remembered; free mode starts off at launch
- [x] Key listening: listen-only event tap + Input Monitoring permission flow
- [x] Sound: built-in General MIDI instruments + load `.sf2`, instrument picker
- [x] Song: load MIDI file → steps; step modes to compare: next note/chord (one track), next onset (all tracks), next beat
- [x] Free mode: minimal indicator that takes focus; keys play notes (piano layout on letter rows, Z/X octave)
- [x] Settings window: hotkey and launch at login
- [x] GitHub: public repo, CI, README

## Next
- [ ] Try the MVP live: permission prompt, step modes, mode switching, free mode focus, settings window

## Later
- [ ] Pick default step mode after user testing
- [ ] Share with friends (zip build; notarize if worth $99/yr)
- [ ] Mac App Store release (Apple Distribution signing, final bundle ID)

