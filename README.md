# Luma Audio

A small, approachable music sketchpad for creating slow, quiet, atmospheric background music for video games.

Luma is not meant to replace a full digital audio workstation. The goal is to make it quick to sketch a mood, balance a few sound layers, preview the result, and export audio for a game.

## First prototype

The current Godot prototype includes:

- A minimal dark desktop interface
- Four atmosphere presets
- Energy, warmth, movement, tempo, and master-level controls
- Five sound layers with individual enable switches and levels
- Procedurally generated live preview audio
- A 20-second stereo WAV sketch export to the Godot user data directory

## Run

1. Install Godot 4.4 or newer.
2. Clone or download this repository.
3. Open the repository folder in Godot.
4. Run the main scene.

No external plugins, accounts, or network connection are required.

## Export location

The prototype writes its WAV export to:

`user://luma_sketch.wav`

In Godot, this is the application's user data directory. Export destination selection and longer renders are planned improvements.

## Important limitations

This is an early interface and audio-engine prototype, not a finished music production tool. The current synthesis is intentionally simple. Presets and controls will evolve as the project develops.

See [AGENTS.md](AGENTS.md) for project principles and contributor/AI-agent instructions.
