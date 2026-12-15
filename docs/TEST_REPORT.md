# QA report · release 1.0.0

**15 December 2026 · Windows 11 x64 · Godot 4.8 stable official 6b1d9928d**

The Windows release was exported with its official x86_64 template. The embedded Windows executable was launched from an extracted copy of the distribution. The tested release executable has SHA-256 `bbcf70a2b1becf26b1f83af299ab73b8b5b577a35f71c5a7da817b9c8e08749b`.

| Check | Observed result | Status |
| --- | --- | --- |
| Clean project initialization and import | Main scene, eight sectors, 25 bones and 12 animation resources | Passed |
| Headless test harness | 80 checks and zero failures | Passed |
| Graphical harness on RX 9070 | 83 checks and zero failures, including the 80 shared checks | Passed |
| Movement and UI | Keyboard and synthetic pad navigation, dead zone, analog latch, rebind and reset, jump, landing, slide, pause, resume, defeat and restart | Passed |
| Mechanics | Ten hazard responses and grace period, energy, cooldowns, powers, score, pickups and combo timeout | Passed |
| Route generator | 128 keys × 512 rows, all ten types encountered, zero violations of reachability, occupancy and determinism | Passed |
| Extended simulation | 6,000 updates of 0.1 s, 13,352 m, 3,115 crystals and five health left on a guided route | Passed |
| Resource growth | Eight sectors, 696 nodes at warm sample and 705 at end, within test thresholds | Passed |
| Profile | Temporary isolated file, save and replace, settings and score reload, truncated JSON, backup recovery and rewrite | Passed |
| Graphics | All four presets, render scale and shadow/AO state. Window requests at 720p, 1080p and 1440p, with desktop bounds applied. Final fullscreen frames at 2560 × 1440 | Passed |
| Archive and native launch | PE machine 0x8664, embedded GDPC marker, archive CRC, clean extraction and native startup | Passed |
| Native release smoke | Built eight sectors, travelled 24.24 m, collected seven crystals, jumped, paused, resumed and used shield. Exit code 0 | Passed |
| Rendering and audio evidence | 19 full-resolution game frames, 37.8-second H.264 trailer with 48 kHz stereo AAC, decoded successfully. Audio peak −4.6 dB | Passed |
| Release measurement | Four independent stage intervals at 1440p High, 165 cap and VSync | [Measured](PERFORMANCE.md) |
| GitHub-hosted workflow, public release and external account | See the repository’s Actions and Releases tabs for current status | Pending |
| Physical controllers, Windows 10, 4K, ultrawide, NVIDIA, driver permutations and listening on speakers | Synthetic controller events and digital audio capture cover part of this scope | Pending |

## Defects found and fixed

The first script import exposed inferred Variant types in procedural geometry, hazard markers and pause handling. Explicit types cleared those errors. An initial frame overexposed the tiger's markings. Adjusting the light, fur and glow restored contrast. The audio pool initially held loop resources at shutdown. Explicit stop, stream clearing and a short drain resolved the repeatable shutdown warning in the smoke tests. Malformed JSON is now checked without a parser error in the console. The first release launch harness supplied an editor-only path argument. Launching the extracted binary without that argument passed. The build script now isolates the test profile in its build directory.

**Outstanding failing automated checks** — none in the final recorded runs. Physical-device and service checks remain open. Gameplay balance still needs human playtesting. See [limitations](KNOWN_LIMITATIONS.md).

## Evidence

- [Graphical test log](evidence/graphics.txt)
- [Release smoke log](evidence/smoke.txt)
- [Benchmark log](evidence/benchmark.txt)
- [Capture log](evidence/album.txt)
- [Reproduction commands](BUILD_GUIDE.md)

The driver uses scripted controls, including an intentionally losing sequence to capture the final screen. The film cuts between regions of one generated course. No illustrated art is used to represent gameplay.
