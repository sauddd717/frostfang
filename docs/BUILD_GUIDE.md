# Build and publish

## Open the source

Extract the source archive. Import the **frostfang** folder containing project.godot with the standard non-.NET [Godot 4.8 Windows editor](https://godotengine.org/download/archive/4.8-stable/). Run Main with F6 or the project with F5. The imported cache is generated locally. A later Godot version may revise import data. Use the pinned version to reproduce this release.

The project requires no add-ons. Game assets are checked in. Only the optional offline asset compiler needs Pillow. Run `python tools/forge.py` from the repository root to regenerate the score, samples, maps, sky and application icon. The compiler was run with Python 3.12 and Pillow 13. Re-import before export.

## Windows build

Start PowerShell in the project root. Use 64-bit Python 3.11 or newer. The complete build command is

```powershell
python tools/build.py
```

On a connected machine this downloads the standard Windows editor and export template pack from the official 4.8-stable release, verifies both pinned SHA-256 values, then extracts the matching Windows files under build/godot in self-contained mode. Allow about 3 GB free for the archives, editor, caches and packages. No machine-wide installation is needed.

For an offline build place the two unchanged archives in Downloads and run

```powershell
python tools/build.py --archives "$HOME\Downloads"
```

For an already installed editor with templates, supply the actual path to the console executable. The release script uses the console version so it can check errors printed to stderr and the QA completion marker.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
python tools/build.py --editor $Godot
```

Use --verify-only to run import and QA without exporting. Full builds place the x64 executable in build, then create the Windows ZIP, source ZIP and SHA256SUMS.txt under dist. The checksum file also covers the executable inside the Windows ZIP. The source ZIP retains dotfiles, generated UIDs and import settings. It excludes the Git database, local build tools, binaries and import caches. The driver expects the repository's directory layout and runs on Windows.

## Individual commands

```powershell
& $Godot --headless --path . --import
& $Godot --headless --path . -- --qa
& $Godot --path . --audio-driver Dummy -- --qa
New-Item -ItemType Directory -Force build
& $Godot --headless --path . --export-release "Windows Desktop" "$PWD\build\FROSTFANG.exe"
& ".\build\FROSTFANG.exe" -- --smoke-test
& ".\build\FROSTFANG.exe" -- --benchmark
```

The debug runner checks the game from the main scene. The exported game includes the two self-check modes and excludes the editor test suite. The engine's generated component notices can be refreshed with `& $Godot --headless --path . --script res://tools/notices.gd`. Keep notices alongside the executable.

## Capture

Run these commands separately. The first overwrites the capture album. Both use isolated progress and scripted controls. The second command records a sequence with cuts between regions using Godot Movie Maker. FFmpeg is only needed for final video compression.

```powershell
& $Godot --path . --audio-driver Dummy -- --capture
& $Godot --path . --fixed-fps 30 --write-movie "$PWD\..\frostfang.avi" -- --film
ffmpeg -i ../frostfang.avi -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart ../frostfang.mp4
```

## Release engineering

The [repository](https://github.com/sauddd717/frostfang) distributes the Windows build and trailer through GitHub Releases. The release notes live in docs/RELEASE_NOTES.md. Keep the MP4 and compiled builds outside Git.

The Windows workflow handles pull requests, the main branch, manual verification and version tags. The build job has read-only repository access. The publishing job can write releases on matching version tags. It leaves an existing release intact. When uploading a recorded trailer, include its SHA-256 in the release manifest and verify every published download against the corresponding local artifact.

For each subsequent version, update project.godot, export_presets.cfg, the version in the interface, the changelog, release notes and download links. Run graphical tests locally and capture new evidence. Tag the checked revision. Build timestamps can change the final bytes, so collect checksums from the exact archives distributed.
