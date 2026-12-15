# Portfolio kit · Saud Alsahli

Use the announcement after the public release is live. Add the verified GitHub Release URL beneath the post. The trailer and the screenshots show the game. Use the two illustrated covers as promotional art with an AI-generated artwork caption.

## LinkedIn announcement

Allow me to announce the launch of FROSTFANG — The Lost Temple.

I wanted to answer a game design question with a software test. If a path changes every time you play, how do you make sure there’s always a way through?

In FROSTFANG, a white tiger races across jungle bridges, temple ruins, floating islands and crystal caverns. The generator leaves one lane open at every obstacle row and limits how far that opening can move. The automated suite checked 65,536 rows across 128 seeds. A separate ten-minute simulation followed the route for more than 13 kilometres.

I directed the project and used OpenAI Codex extensively for implementation, procedural assets, testing and release preparation. The result is an offline Windows x64 game built with Godot 4.8, typed GDScript and real-time Vulkan Forward+ rendering.

The engineering work included separating gameplay from presentation, reusing eight track segments, batching scenery with MultiMesh and recovering damaged local saves. The extracted Windows build ran at 158–160 FPS in four short, capped 1440p High samples on an RX 9070.

The repository includes the editable project, test evidence and a GitHub Actions workflow for validation, Windows export and tagged releases. The local build pipeline was tested end to end.

I’d love to hear how the obstacle cues feel at higher speeds.

#GodotEngine #GameDevelopment #SoftwareEngineering #Vulkan #ProceduralGeneration #DevOps #QualityEngineering

## LinkedIn Projects

**FROSTFANG — The Lost Temple** · Windows 3D endless runner

Directed an AI-assisted game project using Godot 4.8, GDScript and Vulkan Forward+. Designed for offline play with four procedural regions, an animated tiger, persistent progression and a deterministic daily course. Deliverables include a Windows x64 build, automated testing, frame-time measurements and a GitHub Actions release workflow.

## Résumé

**FROSTFANG — The Lost Temple** | Project lead, AI-assisted development | December 2026

- Directed a native Windows game project with modular input, simulation, presentation and persistence systems using Godot 4.8 and typed GDScript.
- Used AI-assisted implementation and QA to validate 65,536 generated rows, exercise a 600-second simulation and test an extracted Windows build with Vulkan Forward+.
- Prepared an automated build and release process covering archive verification, headless checks, x64 export, package smoke testing and SHA-256 checksums.

## GitHub About

An offline 3D white-tiger runner for Windows x64. Godot 4.8, typed GDScript, Vulkan Forward+, four procedural regions, deterministic tests and a reproducible release workflow. AI-assisted development.

## Interview explanation

“I set the direction for an endless runner and used Codex to help implement and test it. I wanted procedural difficulty without unfair rows. The generator chooses a safe lane first and places hazards only in the remaining lanes. Adjacent openings are at most one lane apart. At top sprint, the next row is about 1.08 seconds away and a lane change takes about 0.2 seconds. That gives us a property we can test across seeds. We also ran the real controller against generated rows to catch integration errors. The world reuses eight sections, so a longer run doesn’t require keeping the entire route in memory. The release script extracts and launches its own Windows package to check that it can start outside the editor.”

## What to show

1. Open with the gameplay trailer. The sequence is an edited in-engine capture with scripted inputs.
2. Pair 05-guardians.jpg with 14-islands.jpg to show the visual changes across a run.
3. Use 08-live-performance.jpg to explain the F3 overlay. Quote the separate release benchmark with the cap, device, preset and duration.
4. Open scripts/core/route.gd alongside the fairness test in tests/driver.gd. Explain the guide lane and why the test also simulates real movement.
5. Show tools/build.py and the tagged release job. Distinguish the tested local pipeline from any hosted runs that have not yet occurred.
