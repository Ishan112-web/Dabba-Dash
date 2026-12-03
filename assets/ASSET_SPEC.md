# Dabba Dash - Asset Specification

## Overview
This document specifies all visual and audio assets needed for the MVP (Phases 1-5).
Target: Android (1080×1920 portrait), <60 MB install size.

---

## 1. Food Sprites

### 1.1 Requirements
- **10 food items** × **4 rotation states** = 40 sprites
- Base size: 64×64 px (imported at 2× = 128×128 on device)
- Format: PNG source → WebP lossy (quality 85) for atlas
- Style: Clean, recognizable, culturally accurate Indian food representations
- Color palette from `data/food_items.json`
- Transparent background
- Centered in 64×64 canvas

### 1.2 Food Items & Colors

| Food ID | Name (EN/HI) | Base Shape | Color (Hex) | Rotation States | Visual Notes |
|---------|-------------|------------|-------------|-----------------|--------------|
| roti | Roti / रोटी | 1×2 domino | #E8A87C | 2 (H/V) | Round flatbread, golden brown spots |
| sabzi | Sabzi / सब्जी | 2×2 square | #7CB342 | 1 | Mixed vegetable curry, green/orange |
| chutney | Chutney / चटनी | 1×1 | #6D4C41 | 1 | Small jar, reddish-brown |
| rice | Rice / चावल | 1×3 tromino | #F5F5F5 | 2 | White rice grains, slight yellow tint |
| dal | Dal / दाल | L-tromino | #FFB300 | 4 | Yellow lentils in bowl shape |
| papad | Papad / पापड़ | 1×4 tetromino | #E8A87C | 2 | Thin crisp, circular with ridges |
| pickle | Pickle / अचार | T-tetromino | #D84315 | 4 | Small jar, red oil visible |
| salad | Salad / सलाद | 2×3 rectangle | #4CAF50 | 2 | Green leaves, tomato, cucumber |
| sweet | Sweet / मिठाई | 2×2 + 1 | #EC407A | 4 | Round/rectangular mithai, silver foil |
| egg | Egg / अंडा | 3×3 cross (5 cells) | #FFEB3B | 4 | Boiled egg halves, yellow center |

### 1.3 Naming Convention
```
assets/sprites/food/{food_id}_{rotation}.png
Examples:
- roti_0.png, roti_1.png (0=horizontal, 1=vertical)
- dal_0.png, dal_1.png, dal_2.png, dal_3.png
- chutney_0.png (only 1 rotation)
```

---

## 2. Tiffin Grid & Compartment Assets

### 2.1 Grid Cells
| Asset | Size | Description |
|-------|------|-------------|
| cell_empty.png | 64×64 | Empty grid cell (dark bg) |
| cell_compartment.png | 64×64 | Cell inside compartment (tiffin metal texture) |
| cell_blocked.png | 64×64 | Blocked/unusable cell (darker, X pattern) |
| cell_hover.png | 64×64 | Valid drop target highlight (green tint) |
| cell_invalid.png | 64×64 | Invalid drop target (red tint) |

### 2.2 Compartment Frames
| Asset | Size | Description |
|-------|------|-------------|
| compartment_frame.png | Variable (9-slice) | Metal rim around compartment |
| compartment_corner.png | 16×16 | Corner pieces for frame |
| divider_vertical.png | 4×64 | Vertical divider between compartments |
| divider_horizontal.png | 64×4 | Horizontal divider |

### 2.3 Naming Convention
```
assets/sprites/tiffin/cell_empty.png
assets/sprites/tiffin/cell_compartment.png
assets/sprites/tiffin/cell_blocked.png
assets/sprites/tiffin/frame_metal.9.png (9-slice)
assets/sprites/tiffin/divider_v.png
assets/sprites/tiffin/divider_h.png
```

---

## 3. UI Assets

### 3.1 Buttons
| Asset | States | Size | Description |
|-------|--------|------|-------------|
| btn_primary.png | normal, hover, pressed, disabled | 320×72 | Main actions (Play, Next, Done) |
| btn_secondary.png | normal, hover, pressed, disabled | 320×72 | Secondary (Levels, Settings) |
| btn_icon.png | normal, hover, pressed | 56×56 | Icon buttons (Settings, Stats, Language) |
| btn_palette.png | normal, hover, pressed | 100×100 | Palette piece buttons |

### 3.2 Panels & Containers
| Asset | Size | Description |
|-------|------|-------------|
| panel_bg.png | 9-slice | Dark semi-transparent background |
| panel_card.png | 9-slice | Card-style panel (white/cream) |
| panel_modal.png | 9-slice | Modal dialog background |
| progress_bar_bg.png | 9-slice | Progress bar background |
| progress_bar_fill.png | 9-slice | Progress bar fill (orange) |

### 3.3 HUD Elements
| Asset | Size | Description |
|-------|------|-------------|
| star_empty.png | 28×28 | Empty star (☆) |
| star_filled.png | 28×28 | Filled star (⭐) |
| icon_hint.png | 24×24 | Hint icon (💡) |
| icon_undo.png | 24×24 | Undo icon (↩️) |
| icon_moves.png | 24×24 | Moves counter icon |
| icon_coin.png | 24×24 | Coin icon |

### 3.4 Icons & Decorative
| Asset | Size | Description |
|-------|------|-------------|
| logo_dabba_dash.png | 200×200 | Game logo |
| icon_tiffin.png | 120×120 | Tiffin box icon |
| bg_pattern.png | 512×512 | Subtle background pattern |

### 3.5 Naming Convention
```
assets/sprites/ui/btn_primary.9.png (9-slice)
assets/sprites/ui/btn_secondary.9.png
assets/sprites/ui/btn_icon.9.png
assets/sprites/ui/panel_bg.9.png
assets/sprites/ui/panel_card.9.png
assets/sprites/ui/star_empty.png
assets/sprites/ui/star_filled.png
assets/sprites/ui/icon_hint.png
assets/sprites/ui/icon_undo.png
assets/sprites/ui/icon_coin.png
assets/sprites/ui/logo.png
assets/sprites/ui/bg_pattern.png
```

---

## 4. Chapter Backgrounds

### 4.1 Requirements
- **2 backgrounds for MVP** (Home Kitchen, School Tiffin)
- Size: 1080×1920 (full screen portrait)
- Format: WebP lossy (quality 80)
- Style: Atmospheric, blurred for text readability
- Parallax-ready (separate layers optional)

### 4.2 Backgrounds
| Chapter | File | Theme |
|---------|------|-------|
| home_kitchen | bg_home_kitchen.webp | Warm kitchen, morning light, spices |
| school_tiffin | bg_school_tiffin.webp | School corridor, lockers, bright |

### 4.3 Naming Convention
```
assets/sprites/backgrounds/bg_home_kitchen.webp
assets/sprites/backgrounds/bg_school_tiffin.webp
```

---

## 5. Audio Assets

### 5.1 SFX (OGG Vorbis, 44.1 kHz, mono)
| File | Description | Duration |
|------|-------------|----------|
| place.ogg | Piece placed successfully | ~0.3s |
| rotate.ogg | Piece rotated | ~0.2s |
| error.ogg | Invalid placement | ~0.3s |
| complete.ogg | Level completed | ~0.5s |
| button.ogg | Button press | ~0.1s |
| star.ogg | Star earned | ~0.4s |
| coin.ogg | Coin earned | ~0.2s |
| hint.ogg | Hint used | ~0.3s |
| undo.ogg | Undo used | ~0.2s |
| level_up.ogg | Level up / chapter complete | ~1.0s |

### 5.2 Music (OGG Vorbis, 44.1 kHz, stereo, looping)
| File | Description | Duration |
|------|-------------|----------|
| menu.ogg | Main menu theme | ~60s loop |
| gameplay.ogg | Gameplay ambient | ~120s loop |
| level_complete.ogg | Level complete fanfare | ~5s |

### 5.3 Naming Convention
```
assets/audio/sfx/place.ogg
assets/audio/sfx/rotate.ogg
...
assets/audio/music/menu.ogg
assets/audio/music/gameplay.ogg
assets/audio/music/level_complete.ogg
```

---

## 6. Fonts

### 6.1 Requirements
- **Noto Sans** (Latin) - Regular, Medium, Bold
- **Noto Sans Devanagari** (Hindi) - Regular, Medium, Bold
- Subset to used characters only (reduce size)
- Format: TTF for Godot dynamic fonts, or BMFont atlas

### 6.2 Character Sets
- Latin: Basic Latin + Latin-1 Supplement (for English UI)
- Devanagari: All used Hindi characters from localization files
- Numbers: 0-9, punctuation

### 6.3 Naming Convention
```
assets/fonts/NotoSans-Regular.ttf
assets/fonts/NotoSans-Medium.ttf
assets/fonts/NotoSans-Bold.ttf
assets/fonts/NotoSansDevanagari-Regular.ttf
assets/fonts/NotoSansDevanagari-Medium.ttf
assets/fonts/NotoSansDevanagari-Bold.ttf
```

---

## 7. Import & Compression Settings

### 7.1 Texture Import (Godot)
```ini
# For all sprites (food, UI, tiffin)
[remap]
importer="texture"
type="StreamTexture2D"
path="res://.import/xxx.png-XXXX.import"
metadata={}
importer_options={
  "detect_3d": false,
  "compress/mode": 2,        # Lossy (WebP)
  "compress/lossy_quality": 0.85,
  "compress/hdr_mode": 0,
  "compress/bptc_ldr": false,
  "compress/normal_map": false,
  "flags/repeat": 0,
  "flags/filter": true,      # Bilinear filtering
  "flags/mipmaps": false,
  "flags/anisotropic": false,
  "flags/srgb": true,
  "process/fix_alpha_border": true,
  "process/premultiply_alpha": false,
  "process/normal_map_invert_y": false,
  "stream": false,
  "size_limit": 0,
  "detect_alpha": true,
}
```

### 7.2 Atlas Settings
- Use Godot's TexturePacker (Project → Tools → TexturePacker)
- Max atlas size: 2048×2048
- Padding: 2px
- Strip whitespace: true

### 7.3 Audio Import
```ini
# SFX
[remap]
importer="audio"
type="AudioStreamOGGVorbis"
loop_mode=0
loop=false
quality=0.8  # Medium quality

# Music
loop_mode=1  # Ping-pong or forward
loop=true
quality=0.9  # High quality
```

---

## 8. Asset Creation Pipeline

### 8.1 Tools Recommended
- **Sprites**: Aseprite, Krita, or Photoshop
- **Vector UI**: Figma, Inkscape, or Illustrator
- **Audio**: Audacity (free), Reaper
- **Font Subsetting**: pyftsubset (fonttools), or Glyphhanger

### 8.2 Workflow
1. Create source assets at 2× (128×128 for food, 2160×3840 for backgrounds)
2. Export as PNG
3. Import to Godot (auto-compresses to WebP)
4. Run TexturePacker to create atlases
5. Verify in-game at target resolution
6. Profile memory usage

### 8.3 Quality Checklist
- [ ] All food items recognizable at 64×64
- [ ] Rotation states visually correct
- [ ] UI scales properly at 1080×1920
- [ ] Hindi text renders without missing glyphs
- [ ] Total texture memory < 50 MB
- [ ] Audio files < 5 MB total
- [ ] App size < 60 MB

---

## 9. Placeholder Assets (Current State)

Currently using programmatic rendering:
- Food pieces: Colored rectangles + emoji (in Piece.gd)
- Grid cells: StyleBoxFlat (in GameplayController.gd)
- Buttons: StyleBoxFlat (in scene files)
- No backgrounds, no custom fonts yet

### Next Steps
1. Create food sprites (priority: roti, sabzi, chutney for tutorial levels)
2. Create tiffin grid assets
3. Create UI button/panel assets
4. Add chapter backgrounds
5. Import and subset fonts
6. Run TexturePacker
7. Replace programmatic rendering with sprites

---

*Generated for Dabba Dash MVP - Update as assets are created*