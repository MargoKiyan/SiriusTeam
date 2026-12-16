# Foozle Science Fiction Labs — Asset Library Documentation

> **Generated:** 2026-11-25  
> **Source:** `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/`  
> **Generated resources:** `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/`

---

## 1. TileSet Resources

### 1.1 Laboratory TileSet (with physics)
**Path:** `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_laboratory_tileset.tres`

| Property | Value |
|----------|-------|
| Tile size | 32×32 px |
| Atlas texture | `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Tileset/level_tileset.png` |
| Atlas dimensions | 300×300 px → 9×9 grid (81 tiles) |
| Tiles created | 81 (indices 0–80) |
| Physics layers | 2 |

**Physics layer configuration:**

| Layer | Collision Layer | Collision Mask | Purpose |
|-------|----------------|----------------|---------|
| 0 (physics_layer_0) | 256 (`ground`) | 1 (`player`) | Solid ground tiles |
| 1 (physics_layer_1) | 512 (`one_way_ground`) | 1 (`player`) | One-way platforms |

> **Note:** All 81 tiles currently have full-square collision on `physics_layer_0`. Per-tile collision shapes should be refined using `tileset_edit_physics` for specific tile types (slopes, corners, one-way platforms).

**Tile grid coordinates (atlas):**
- Column 0–8, Row 0–8 → Tile ID = `row * 9 + col`
- Example: Tile (0,0) = ID 0, Tile (8,8) = ID 80

---

### 1.2 Decorative TileSet (no physics)
**Path:** `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_decor_tileset.tres`

| Property | Value |
|----------|-------|
| Tile size | 32×32 px |
| Atlas texture | `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Decor/full decor tiles.png` |
| Atlas dimensions | 96×96 px → 3×3 grid (9 tiles) |
| Tiles created | 9 (indices 0–8) |
| Physics | Disabled |

**Tile grid coordinates (atlas):**
- Column 0–2, Row 0–2 → Tile ID = `row * 3 + col`
- Tiles 0–8 correspond to `decor_1.png` through `decor_8.png` (plus one extra)

---

## 2. SpriteFrames Resources (Animations)

All animations use original spritesheets without modification. Frame dimensions and counts derived from source images.

### 2.1 Moving Platform
| Resource | Path |
|----------|------|
| **Move (looping)** | `res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/foozle_platform_moving.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `move` | 65 | 15 | ✅ | `Tileset/platform_moving.png` (6240×95) | 96×95 |

---

### 2.2 Barrier & Control Panel
| Resource | Path |
|----------|------|
| **Barrier Idle** | `.../Generated/foozle_barrier.tres` |
| **Barrier Deactivate** | `.../Generated/foozle_barrier_deactivate.tres` |
| **Control Panel Idle** | `.../Generated/foozle_control_panel.tres` |
| **Control Panel Deactivate** | `.../Generated/foozle_control_panel_deactivate.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` (barrier) | 18 | 12 | ✅ | `Barrier_Control_Panel/barrier_idle.png` (576×64) | 32×64 |
| `deactivate` (barrier) | 18 | 12 | ❌ | `Barrier_Control_Panel/barrier_deactivate.png` (576×64) | 32×64 |
| `idle` (control panel) | 20 | 12 | ✅ | `Barrier_Control_Panel/control_panel_idle.png` (640×32) | 32×32 |
| `deactivate` (control panel) | 20 | 12 | ❌ | `Barrier_Control_Panel/control_panel_deactivate.png` (640×32) | 32×32 |

---

### 2.3 Laser Traps
| Resource | Path |
|----------|------|
| **Laser Idle** | `.../Generated/foozle_laser.tres` |
| **Laser Activate** | `.../Generated/foozle_laser_activate.tres` |
| **Laser Deactivate** | `.../Generated/foozle_laser_deactivate.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` | 8 | 12 | ✅ | `Traps/laser_idle.png` (256×32) | 32×32 |
| `activate` | 12 | 15 | ❌ | `Traps/laser_activate.png` (384×32) | 32×32 |
| `deactivate` | 9 | 15 | ❌ | `Traps/laser_deactivate.png` (288×32) | 32×32 |

---

### 2.4 Laser Spikes
| Resource | Path |
|----------|------|
| **Laser Spikes Idle** | `.../Generated/foozle_laser_spikes.tres` |
| **Laser Spikes Activate** | `.../Generated/foozle_laser_spikes_activate.tres` |
| **Laser Spikes Deactivate** | `.../Generated/foozle_laser_spikes_deactivate.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` | 10 | 12 | ✅ | `Traps/laser_spikes_idle.png` (320×32) | 32×32 |
| `activate` | 10 | 15 | ❌ | `Traps/laser_spikes_activate.png` (320×32) | 32×32 |
| `deactivate` | 8 | 15 | ❌ | `Traps/laser_spikes_deactivate.png` (256×32) | 32×32 |

---

### 2.5 Laser Turret
| Resource | Path |
|----------|------|
| **Laser Turret Idle** | `.../Generated/foozle_laser_turret.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` | 17 | 12 | ✅ | `Traps/laser_turret.png` (544×32) | 32×32 |

---

### 2.6 Saw Traps
| Resource | Path |
|----------|------|
| **Saw Idle** | `.../Generated/foozle_saw.tres` |
| **Saw Activate** | `.../Generated/foozle_saw_activate.tres` |
| **Saw Deactivate** | `.../Generated/foozle_saw_deactivate.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` | 6 | 12 | ✅ | `Traps/saw_idle.png` (192×32) | 32×32 |
| `activate` | 13 | 15 | ❌ | `Traps/saw_activate.png` (416×32) | 32×32 |
| `deactivate` | 13 | 15 | ❌ | `Traps/saw_deactivate.png` (416×32) | 32×32 |

---

### 2.7 Electric Turret
| Resource | Path |
|----------|------|
| **Electric Turret Idle** | `.../Generated/foozle_electric_turret.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` | 50 | 12 | ✅ | `Traps/electric_turret.png` (1600×32) | 32×32 |

---

### 2.8 Wall Blades
| Resource | Path |
|----------|------|
| **Wall Blades Idle** | `.../Generated/foozle_wall_blades.tres` |

| Animation | Frames | FPS | Loop | Source | Frame Size |
|-----------|--------|-----|------|--------|------------|
| `idle` | 29 | 12 | ✅ | `Traps/wall_blades.png` (928×32) | 32×32 |

---

## 3. Physics Layer Reference (Project Settings)

Layer names from `layer_names_get` (2d_physics):

| Layer Index | Name | Bitmask | Used By |
|-------------|------|---------|---------|
| 1 | `player` | 1 (1<<0) | Player collision_layer |
| 9 | `ground` | 256 (1<<8) | TileMap ground collision_layer |
| 10 | `one_way_ground` | 512 (1<<9) | TileMap one-way collision_layer |
| 17 | `transitions` | 65536 (1<<16) | Area exits |

**Foozle Laboratory TileSet mapping:**
- `physics_layer_0` → `collision_layer = 256` (`ground`), `collision_mask = 1` (`player`)
- `physics_layer_1` → `collision_layer = 512` (`one_way_ground`), `collision_mask = 1` (`player`)

---

## 4. Removed showcase scene

The unused Foozle showcase scene and obsolete screenshot entry were removed during menu cleanup. All generated asset resources remain available. The active laboratory uses `res://scenes/levels/world_1/area_1_lab.tscn`.

## 5. Validation Results

### 5.1 Resource Creation — ✅ Success
All 20 resources created without errors:
- 2 TileSet resources (`.tres`)
- 18 SpriteFrames resources (`.tres`)

### 5.2 Scene Execution — ✅ Success
- Test scene launched via `game_start`
- Ran for 3+ seconds without crashes
- No errors in `editor_get_console` (error/warning filters)
- No errors in `debugger_get_log`

### 5.3 Screenshot — ✅ Captured
- `runtime_screenshot` saved to `scenes/test/foozle_test_screenshot.png`
- Resolution: 3024×1701
- Shows all animated objects rendering correctly

### 5.4 Known Limitations
1. **Laboratory TileSet collision** — All 81 tiles have full-square collision on `physics_layer_0`. Real-world usage requires per-tile collision editing via `tileset_edit_physics` for:
   - Slope tiles (partial collision)
   - Corner tiles
   - One-way platform tiles (move to `physics_layer_1`)
   - Empty/decorative tiles (remove collision)

2. **Atlas grid mismatch** — Source `level_tileset.png` is 300×300 (not cleanly divisible by 32). The tool created a 9×9 grid (81 tiles) covering 288×288. The right/bottom 12px margins are unused.

3. **Decoration atlas** — `full decor tiles.png` is 96×96 (3×3 grid) but only 8 decor PNGs exist individually. Tile index 8 may be empty/duplicate.

4. **Animation frame counts** — Derived from spritesheet width ÷ frame width. Some counts may include blank frames if spritesheets have padding.

---

## 6. Tool Calls Summary

| Phase | Tool | Call Count | Status |
|-------|------|------------|--------|
| **Inspect** | `layer_names_get` | 2 | ✅ |
| **Inspect** | File system (`file`, `ls`) | ~30 | ✅ |
| **Create** | `tileset_create` | 2 | ✅ |
| **Create** | `tileset_setup_layers` | 1 | ✅ |
| **Create** | `spriteframes_from_spritesheet` | 18 | ✅ |
| **Validate** | `game_start` | 1 | ✅ |
| **Validate** | `debugger_get_log` | 1 | ✅ |
| **Validate** | `editor_get_console` | 2 | ✅ |
| **Validate** | `runtime_screenshot` | 1 | ✅ |
| **Validate** | `game_stop` | 1 | ✅ |

---

## 7. Files Created

```
assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Generated/
├── foozle_laboratory_tileset.tres           # Main TileSet with physics
├── foozle_decor_tileset.tres                # Decor TileSet (no physics)
├── foozle_platform_moving.tres              # 65-frame platform animation
├── foozle_barrier.tres                      # Barrier idle (18 frames)
├── foozle_barrier_deactivate.tres           # Barrier deactivate (18 frames)
├── foozle_control_panel.tres                # Control panel idle (20 frames)
├── foozle_control_panel_deactivate.tres     # Control panel deactivate (20 frames)
├── foozle_laser.tres                        # Laser idle (8 frames)
├── foozle_laser_activate.tres               # Laser activate (12 frames)
├── foozle_laser_deactivate.tres             # Laser deactivate (9 frames)
├── foozle_laser_spikes.tres                 # Laser spikes idle (10 frames)
├── foozle_laser_spikes_activate.tres        # Laser spikes activate (10 frames)
├── foozle_laser_spikes_deactivate.tres      # Laser spikes deactivate (8 frames)
├── foozle_laser_turret.tres                 # Laser turret idle (17 frames)
├── foozle_saw.tres                          # Saw idle (6 frames)
├── foozle_saw_activate.tres                 # Saw activate (13 frames)
├── foozle_saw_deactivate.tres               # Saw deactivate (13 frames)
├── foozle_electric_turret.tres              # Electric turret idle (50 frames)
├── foozle_wall_blades.tres                  # Wall blades idle (29 frames)


ASSETS.md                                    # This documentation
```
## Audit addendum — 2026-11-25

The 2026-11-25 audit loaded 250 project/addon script, scene and resource files, instantiated 19 PackedScenes, and checked the bounds of 326 frames in SpriteFrames resources. No missing external paths or case mismatches were found. These checks validate resource integrity, not the gameplay suitability of every decorative tile or hazard animation. The tile-collision limitations listed above remain design work, not completed collision authoring.

The active starting level is `scenes/levels/world_1/area_1_lab.tscn`, with TileMapLayer collisions and authored office art. The five-chapter route and its entry points are documented in [CAMPAIGN.md](CAMPAIGN.md). Later rooms use the deck atlas, configurable room layouts, and chapter ambience in `assets/campaign/`.
