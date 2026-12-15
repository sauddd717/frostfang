# Contributing

Use Godot 4.8 stable, typed GDScript and the checked-in import settings. Branch from main. Keep changes small enough to review and explain any balance changes in docs/GAME_DESIGN.md.

Run the project import and headless suite before opening a pull request. Use the graphical suite for changes to input, the camera, UI or renderer. For route changes, include the failing seed, sector index and a test that checks the invariant. For visual changes include a real game capture and the graphics profile.

Keep binaries and generated caches outside Git. Include source, license, modification history and attribution for every new asset. Do not upload saves, access tokens, personal paths or private screenshots.
