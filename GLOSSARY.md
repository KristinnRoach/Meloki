# Glossary

Plain-English definitions for key terms in this project. Use these exact words in code, comments, and replies.

- **Meloki**: the typing-to-music menu bar app (song, generative, and free modes).
- **QuickKeyz**: the musician utility menu bar app that turns the keyboard into a piano with one shortcut, without Input Monitoring.
- **Enabled**: whether the app (or current mode in Meloki) is on. One toggle, one hotkey, and Esc turns it off.
  - *Avoid*: a separate on/off per mode
- **Mode**: what key presses do while Meloki is enabled: song, generative or free mode. Only these are called "modes".
  - *Not to confuse with*: step mode, which is a song mode option
- **Song mode**: typing in any app plays the next step of the chosen song. Silent until a song is chosen.
  - *Not to confuse with*: the song itself (the MIDI file)
- **Generative mode**: typing in any app plays notes Meloki makes up (for now, a random melody). The default mode in Meloki.
- **Free mode**: Meloki's built-in piano mode — a small panel takes keyboard focus and the keys play notes according to the chosen keymap. Always starts off at launch.
- **Keymap**: how physical keyboard keys map to MIDI notes in QuickKeyz and free mode (Major, Minor, Pentatonic, Chromatic, or Piano).
- **Step**: the notes one key press plays in song mode.
- **Step mode**: how a song is split into steps: one track, all tracks, or one beat at a time (UI: "Each Key Plays").
  - *Avoid*: typing mode
- **Sound bank**: a `.sf2`/`.dls` file of instruments (UI: "SoundFont"; folder: Sounds). None chosen means the macOS built-in sounds.
- **Program**: one General MIDI instrument (0–127) inside a sound bank.
