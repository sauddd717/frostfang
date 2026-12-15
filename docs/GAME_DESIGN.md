# Game design

**Frostfang** follows a chain of light through a ruined temple complex. A run rewards reading the track early, collecting long crystal chains and spending energy before a difficult row.

## Rules and balancing

- The tiger starts with five hearts and 75 energy. Energy regenerates at 3.1 units per second. Each crystal restores two, up to 100.
- A collision costs one heart and grants 1.35 seconds of recovery. Reaching zero ends a run. Falling into a missing tile is represented by damage and recovery on the course.
- The game awards four points per metre plus 25 times the active multiplier per crystal. Every six consecutive pickups adds one multiplier step up to ×5. A hit or 4.8 seconds without a pickup ends the chain. Blocking a hit adds 40.
- XP equals the integer portion of 0.6 per metre plus four per crystal. Level equals one plus the integer square root of XP divided by 150 inside the root. Sunfire unlocks at 150 XP, Amethyst at 600. The journal tracks eight achievements, best score and accumulated results.
- Base speed increases from 10.6 to 21 m/s. Sprint multiplies speed by 1.32. Time warp multiplies it by 0.55 without slowing the controls. Abilities may overlap and each has a separate cooldown.

| Power | Cost | Active / cooldown, seconds | Effect |
| --- | ---: | ---: | --- |
| Celestial Shield | 30 | 5 / 13 | Blocks all hazards |
| Crystal Magnet | 20 | 7 / 12 | Pulls crystals within seven metres across lanes |
| Frost Sprint | 28 | 4 / 10 | Raises forward speed |
| Time Distortion | 24 | 4.5 / 14 | Slows travel and environmental animation |
| Spirit Dash | 16 | 1.6 / 5 | Passes solid obstacles while gaps remain dangerous |

## Fairness by construction

A row appears halfway through a 30-metre sector. One lane is excluded from obstacle generation. Even guide indices are centred and intervening indices use a seed-derived side. This admits a continuous path with at most one required lane change per row. One lane takes about 203 ms. At peak sprint, adjacent rows are about 1.08 seconds apart. The moving gate, falling rock and spinning wheel stay in their marked lane. The test suite checks both the mathematical constraint and the actual gameplay loop.

| Indicator | Response | Variants |
| --- | --- | --- |
| Up | Jump or change lanes | Log, fractured bridge, gap, high slab |
| Down | Slide or change lanes | Magical beams, low arch |
| Cross | Change lanes or use protection | Ruined pillar, moving gate, falling rock, rotating wheel |

The route combines sinusoidal offsets with a steeper tanh bend. The tiger steers automatically through curves. There are no manual 90-degree corner prompts. Road, collision and collection share longitudinal distance, with a single decision point 0.38 m before the row centre. A jump needs more than 0.72 m of height there. The design favours readable outcomes over mesh-level contact physics.

Every 12 sectors the palette, skyline and scenery change. Jungle palms give way to warm temple courts, bright islands and the darker caverns. The cycle repeats after 1,440 metres. The journal retains lifetime progress between runs. Daily mode seeds the same generator with the local calendar date.
