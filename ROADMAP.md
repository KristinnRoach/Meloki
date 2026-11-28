# Roadmap

Status overview only: one line per item, no implementation details.

## Done
- [x] Scaffold: menu bar app shell, MelokiKit package, build/test/run via `make`
- [x] On/off: menu toggle + global hotkey (default ⌃⌥M), remembered across launches
- [x] Key listening: listen-only event tap + Input Monitoring permission flow

## Next (MVP)
- [ ] Sound: built-in General MIDI instruments + load `.sf2`, instrument picker
- [ ] Song: load MIDI file → steps; typing modes to compare: next note/chord (one track), next onset (all tracks), next beat
- [ ] Free mode: hotkey shows minimal indicator that takes focus; keys play notes; Esc/hotkey exits
- [ ] Settings: hotkeys, file pickers, launch at login

## Later
- [ ] Pick default typing mode after user testing
- [ ] Share with friends (zip build; notarize if worth $99/yr)
- [ ] Mac App Store release (Apple Distribution signing, final bundle ID)

## Open questions
- Free mode key → note layout
