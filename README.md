![FROSTFANG illustrated promotional cover](media/key-art.png)

# FROSTFANG — The Lost Temple

**A native Windows x64 endless runner by Saud Alsahli** · Godot 4.8 · Typed GDScript · Vulkan Forward+

Guide Frostfang, a white tiger with luminous markings, across a chain of ruined sky bridges. Crystals trace a safe line past moving gates, falling rocks and broken stone. Spend energy to phase through danger or bend time long enough to recover a combo.

*The illustrated banner is AI-generated promotional art. Every image below is a frame from the running game.*

## Download and play

[**Download FROSTFANG for Windows x64**](https://github.com/sauddd717/frostfang/releases/download/v1.0.0/FROSTFANG-Windows-x64-v1.0.0.zip) · [Gameplay trailer](https://github.com/sauddd717/frostfang/releases/download/v1.0.0/FROSTFANG-Trailer.mp4) · [SHA-256 checksums](https://github.com/sauddd717/frostfang/releases/download/v1.0.0/SHA256SUMS.txt) · [Release notes](https://github.com/sauddd717/frostfang/releases/tag/v1.0.0)

Extract the Windows ZIP and run **FROSTFANG.exe**. The game pack is embedded. No engine installation or account is needed. The executable is unsigned.

[Player guide and troubleshooting](docs/PLAY.md) · [Build and test](docs/BUILD_GUIDE.md) · [QA results](docs/TEST_REPORT.md) · [Full gallery](media/screens/)

The 37.8-second gameplay montage was recorded in Godot at 1080p and 30 fps using scripted controls and cuts between regions.

| The Celestial Jungle | The Forgotten Temple |
| --- | --- |
| ![Jungle approach](media/screens/05-guardians.jpg) | ![Temple crossing](media/screens/10-temple.jpg) |
| **The Floating Kingdom** | **The Crystal Caverns** |
| ![Sky bridges](media/screens/14-islands.jpg) | ![Cave passage](media/screens/17-cascade.jpg) |

## The run

- Four regions cycle every 1,440 metres. Ten hazard variants share three cues. Jump at an up arrow, slide under a down arrow or dodge a red cross.
- Five independently timed powers draw from a shared energy reserve. Shield, Magnet, Sprint, Time warp and Spirit dash can overlap.
- Three coat choices including the starting Moonstone coat, eight achievements, daily seeded runs and a local journal. Completed runs bank XP.
- Twelve skeletal animation states, a damped chase camera, procedural music, spatial water ambience and configurable motion effects.

| Action | Keyboard | Xbox / PlayStation |
| --- | --- | --- |
| Change lane | A / D or arrows | D-pad or left stick |
| Jump | Space | A / Cross |
| Slide | S or Down | B / Circle |
| Use power | Shift | X / Square |
| Select power | Q | RB / R1 |
| Confirm / pause | Enter / Escape | A or Cross / Menu or Options |
| Restart after defeat | R | Select Run again |
| Toggle fullscreen / metrics | F11 / F3 | Display menu / keyboard shortcut |

Use Settings to remap gameplay actions, tune dead zone and vibration, balance audio and select graphics options. Physical controller compatibility still needs hardware tests.

## Requirements

Windows 10 or 11 x64 is the intended platform. Use a modern Vulkan-capable GPU, current driver and around 200 MB free for the extracted release and profile. Testing used Windows 11 and a Radeon RX 9070. Minimum CPU, memory and GPU specifications have not been established. All progress is local to %APPDATA%\Frostfang.

## How it works

```mermaid
flowchart TD
  Controls["Player controls"] --> Loop["Scene controller"]
  Loop --> Run["Runner and powers"]
  Loop --> World["Eight recycled sectors"]
  Seed["Route key and row"] --> World
  World --> |contacts| Run
  Run --> |events| Loop
  Loop --> UI["HUD and sound"]
  Loop --> Save["Validated local saves"]
  World --> Render["Tiger, scenery and camera"]
```

The generator reserves a clear lane before choosing obstacles. Successive openings are at most one lane apart. The controller can complete that shift in about 203 ms, compared with 1.08 s between rows at maximum sprint. A seeded simulation uses this rule to drive a real run through the four regions.

Beveled pavers, foliage, guardian statues and crystals are generated from reusable meshes. MultiMesh batches repeated scenery by sector. Directional shadows, animated spatial shaders, GPU particles, normal maps, bloom and optional screen-space effects define the nighttime palette. Distant detail is culled. Render scaling, FSR 1, AA, fog and other options change actual renderer settings.

[Architecture](docs/SYSTEM_ARCHITECTURE.md) · [Game design](docs/GAME_DESIGN.md) · [Performance and measurements](docs/PERFORMANCE.md)

## Build and test

Import project.godot in the standard Godot 4.8 editor. On Windows with Python 3.11+ the following command verifies the official toolchain downloads, runs the headless suite and produces tested packages under dist.

```powershell
python tools/build.py
```

For offline archives, preinstalled editors, graphical QA, movie capture and publication steps, see the [build guide](docs/BUILD_GUIDE.md). GitHub Actions runs the same script on changes to main, pull requests and version tags. A matching version tag triggers a separate publishing job.

The local suite passed 80 headless checks and 83 graphical checks including those same 80. It evaluated 65,536 obstacle rows and a ten-minute simulation. The Windows ZIP was independently extracted and started using Vulkan. Read the [test report](docs/TEST_REPORT.md) for scope.

## Scope and next steps

The animated tiger uses overlapping bone-attached forms. Scenery shares procedural assets between regions. The collision model judges the occupied lane and action height at each row. There are no mid-run checkpoints. [Known limitations](docs/KNOWN_LIMITATIONS.md) include outstanding hardware and hosted CI checks.

Future priorities are hands-on controller testing, broader driver coverage, additional route patterns and a continuous skinned tiger mesh.

## Credits and reuse

**Saud Alsahli** led the project and supplied the creative and engineering brief. OpenAI Codex assisted extensively with implementation, procedural assets, testing, packaging and documentation. The promotional illustrations were generated with OpenAI image generation. The runtime uses original generated content and the official Godot engine.

[MIT license](LICENSE) · [Asset manifest](docs/ASSET_LICENSES.md) · [Component notices](THIRD_PARTY_NOTICES.md) · [Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)
