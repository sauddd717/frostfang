# Known limitations and field checks

## Current scope

- The tiger uses articulated overlapping meshes, an animated skeleton and a procedural fur shader. There is no strand simulation, imported motion capture or continuous skinned hide. The in-game model is more stylized than the promotional paintings.
- The route steers through generated bends. There are no manual right-angle turn inputs. Hazards use lane and height thresholds and one contact decision per row. The collapsing bridge is lane-local. Missed gaps cost a heart and return the player to the road.
- All four regions are playable and use related procedural architecture. The jungle has the densest foliage. The skyline, islands and water curtains are decorative. No free-roam, combat or environmental destruction system is included.
- Lighting uses ambient sky, directional and local lights, optional screen-space reflections, AO, fog and bloom. There are no dedicated reflection probes, real-time global illumination, true motion blur, texture-quality selector, mesh simplification chain or hand-authored occlusion volumes. Visibility ranges handle distant detail.
- The chase camera follows a known track. It has no arbitrary geometry sweep. Occasional foreground decoration or bright effects can overlap the view. Some shader time continues on pause. The performance display gives engine measurements where available.
- Progress is local to one profile. Completed runs bank results. Quit, abandon or restart before defeat loses the unbanked run. There is no suspended run recovery. Daily mode trusts the local date. No cloud saves, leaderboards, networking or telemetry.
- This is an unsigned Windows build. Keep the notices and verify hashes. Use the release checksums to verify file integrity.

## Remaining checks

Test physical DualSense, Xbox and generic compatible pads, disconnection, vibration, non-English Windows key layouts, audible speaker balance, high-DPI multi-monitor layouts, 4K and ultrawide displays. Confirm a clean Windows 10 launch, alternate graphics drivers and actual GitHub Actions before advertising broad compatibility. Assess speed and readability with human testers.
