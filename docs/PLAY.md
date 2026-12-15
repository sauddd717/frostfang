# Play FROSTFANG — The Lost Temple

**Saud Alsahli · v1.0.0 · Windows x64**

1. Download the Windows ZIP from the repository's Releases page. Check its SHA-256 against SHA256SUMS.txt.
2. Select **Extract All** in File Explorer. Choose a writable folder and launch **FROSTFANG.exe**. Keep these notices with any redistributed copies.
3. Choose Start run. Collect the cyan crystals to build a multiplier and charge powers. The daily course uses today's local date.

The game is offline and self-contained. It requires a compatible Vulkan graphics driver. No Godot installation, account, admin rights or service is needed. The target platforms are Windows 10 and 11 x64. Validation was on Windows 11.

| Action | Keyboard | Standard pad |
| --- | --- | --- |
| Change lanes | A/D or arrows | Left stick or D-pad |
| Jump | Space | A / Cross |
| Slide or descend | S or Down | B / Circle |
| Cycle power | Q | RB / R1 |
| Activate | Shift | X / Square |
| Confirm | Enter | A / Cross |
| Back or pause | Escape | B or Menu / Options |
| Retry after defeat | R | Run again |
| Display mode | F11 | Settings → Display |
| Performance overlay | F3 | Keyboard shortcut |

Follow the crystal line for a clear lane. A gold up arrow marks a jump. A gold down arrow marks a slide. Change lanes at a red cross. Shield absorbs any hazard, including gaps. Spirit dash only phases through solid obstacles. Replays use the same route. Return to the title for a fresh seed.

## Troubleshooting

- This is an unsigned independent release. Windows SmartScreen may display a reputation warning. Check the source and hashes before deciding to run the game. Leave Windows security controls enabled.
- For slow frames, choose Medium and reduce render scale. FSR 1 works below 100%. Turn down shadows, fog and reflections.
- F11 switches between windowed and borderless. Window sizes are limited by the desktop work area. Fullscreen follows the monitor.
- For a missing controller, connect the gamepad before launch, check its mapping in Windows, and try the remap page. Stick movement requires a return to neutral for each step.
- Saves are local to %APPDATA%\Frostfang. Close the game before copying profile.json and profile.json.bak. If the main file fails validation, the game tries the temporary file and backup. To reset settings, rename the folder after making a copy. This resets the visible progress until the copy is restored.
- On startup failure, inspect the log in the same folder under logs. Include the driver version, settings and reproduction steps in an issue. Omit personal paths and identifiers.
