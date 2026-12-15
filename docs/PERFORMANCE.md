# Runtime performance

## Measured Windows release

On 15 December 2026 the executable extracted from the Windows release ZIP ran its local benchmark with Vulkan 1.4.359, Forward+, AMD Radeon RX 9070, 2560 × 1440 fullscreen, High preset, 100% render scale, VSync and a 165 FPS limit. The audio driver was set to Dummy. The run used automated input in the Windows workspace. The timings are intervals between game loop frames. They do not measure monitor presentation, input latency, GPU-only time or sustained uncapped performance.

Each stage discards its first 1.5 seconds, then samples eight seconds. The program switches to each environment directly. The table covers 5,086 intervals. Results include frame pacing variability and reflect the capped test configuration.

| Stage | Samples | Mean FPS | Median ms | p95 ms | p99 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Celestial Jungle | 1,274 | 159.18 | 3.83 | 13.46 | 16.08 |
| Forgotten Temple | 1,265 | 158.12 | 4.40 | 13.32 | 18.83 |
| Floating Kingdom | 1,279 | 159.94 | 3.71 | 13.30 | 15.55 |
| Crystal Caverns | 1,268 | 158.31 | 4.09 | 13.38 | 17.09 |

[Raw release output](evidence/benchmark.txt) · [QA scope](TEST_REPORT.md)

The frame rate target is 60 FPS at 1440p on suitable systems. This single-machine result is a short sample. It does not establish a sustained minimum or predict performance on NVIDIA, integrated graphics, other drivers or battery-powered devices.

## Reproduce

From the extracted Windows directory in PowerShell, run

```powershell
$exe = Join-Path $PWD "FROSTFANG.exe"
$log = Join-Path $PWD "benchmark.txt"
Start-Process -FilePath $exe -ArgumentList "--log-file `"$log`" --audio-driver Dummy -- --benchmark" -Wait
Get-Content -LiteralPath $log
```

Benchmark mode bypasses the player's save, uses the default High profile and runs at the desktop resolution. Check the printed device and viewport. Use F3 during normal play to inspect FPS, smoothed frame time, scene object count, render draw calls and engine static memory when reported by the running build.

## Design and tradeoffs

- An eight-sector ring bounds scenery and collectible roots. Track generation uses shared meshes and materials. MultiMesh batches group repeated plants and architecture per sector to keep culling local. Small foliage disappears at range. Godot supplies frustum culling.
- Curve coordinates are evaluated in periodic space. Segment z coordinates are relative to the runner to limit drift. Nearby rows use scalar contact tests. The step cap avoids skipping an entire row in one update.
- Light fade distances, quality-dependent shadow range, GPU particle counts, texture mipmaps and VRAM-compressed maps control GPU work. Render-scale choices range from 50% to 125%. FSR 1 is available for sub-native resolutions. Bloom, volumetric fog, SSAO, SSR and AA change actual rendering state.
- The profile uses a fixed audio pool. Decorative hazard nodes are recreated on sector recycling. Startup builds one sector per frame. There is no background streaming thread or baked occluder set. Detailed settings can diverge from the preset name, which identifies the most recent baseline.
- In the graphical 600-second accelerated simulation, Godot static allocation was 94.75 MiB at the warm sample and 96.21 MiB at the end. This excludes driver, audio hardware and some native allocations. It is a bounded-growth check, not a complete leak analysis.
