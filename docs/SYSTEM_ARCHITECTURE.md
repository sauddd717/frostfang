# Runtime architecture

The main scene owns one live Runner, one Temple and a CanvasLayer containing Interface. Profile and Sound are autoloads because their state outlives individual runs. The underlying simulation can be constructed without a scene. Route is a collection of deterministic functions. Its only inputs are the segment number, distance and key.

```mermaid
flowchart TD
  Input["Keyboard, pad and menu events"] --> Main["Expedition"]
  Main --> Runner["Runner simulation"]
  Main --> Temple["Temple and eight sectors"]
  Runner --> |events| Main
  Temple --> |hazards and pickups| Runner
  Route["Deterministic route"] --> Temple
  Temple --> Tiger["Skeleton and animation tree"]
  Temple --> Camera["Chase camera"]
  Main --> Hud["Interface"]
  Main --> Profile["Validated local profile"]
  Main --> Audio["Audio pool"]
  Profile --> Options["Graphics and sound options"]
  Options --> Temple
```

## Frame and lifecycle

1. Startup loads the profile and sound resources, sets up the environment, builds eight actual sectors across successive frames, then displays the title. The progress bar measures generated sectors. Loading the preloaded assets themselves is synchronous.
2. Start chooses a random key or a local date. A retry keeps that key and replaces the simulation. The guide lane and obstacles are sampled without needing any previous sectors.
3. Each frame clamps elapsed time to 120 ms and subdivides into steps of at most 1/120 s. This limits forward movement to about 0.231 m per step at top sprint. Only nearby sectors evaluate contacts during the substeps. The world makes a final visual update with current values and moves the camera.
4. Runner emits events for sounds, powers, impacts, crystals and defeat. The main scene routes vibration and notifications and commits totals only after a defeat. Nested pages preserve their return selection. Pause stops simulation, world processing and cooldowns. Some GPU effects use global shader time.
5. Profile serializes a versioned JSON dictionary to user://profile.json.tmp and validates it before replacement. A validated previous file is copied to .bak. Recovery checks the main file, temporary copy and backup, in that order. Settings and key bindings are range checked. This format provides basic crash recovery. It is editable and has no anti-cheat mechanism.

## Rendering ownership

The palette shares meshes and materials. A Sector batches repeated instances by mesh and material. Sector roots recycle every 30 metres and move relative to the runner's local origin. Rebuilding a sector refreshes transforms, swaps hazard children and resets the checked flag. Crystal roots remain pooled. Lateral coordinates follow the normal to the centreline. The camera reads the same curve at look-ahead and trailing distances.

Tiger builds 25 bones, 12 animation resources and an AnimationTree state machine at runtime. Shape pieces follow BoneAttachment3D nodes. Curves control stride phase, paw folding, spine roll, tail delay and impact states. The character is a stylized segmented rig. Its surface uses a custom stripe and rim shader. Editing the proportions and action curves is done in scripts/player/tiger.gd.

## Source map

| Location | Responsibility |
| --- | --- |
| scripts/core | Scene lifecycle, navigation and deterministic route |
| scripts/player | Simulation, action curves, chase camera |
| scripts/world | Procedural meshes, material cache, sector lifecycle, obstacles and environment |
| scripts/systems | Profile, quality settings, audio and local benchmark |
| scripts/ui | Scalable interface, prompt mapping and counters |
| assets | Original shaders, generated PCM, icon and tile maps |
| tests | Headless and graphical QA, capture director |
| tools | Asset compiler, notices and Windows release automation |
