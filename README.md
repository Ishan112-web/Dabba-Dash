# Dabba Dash

A fast-paced 2D arcade game built with Godot 4. Inspired by classic lunchbox delivery games — dash through chaotic kitchens, dodge obstacles, and deliver dabbas on time.

## Features

- **Smooth 2D Platforming** — Responsive controls with physics-based movement
- **Procedural Level Generation** — Endless replayability with dynamic kitchen layouts
- **Multiple Game Modes** — Campaign, Endless, and Time Attack
- **Power-ups & Upgrades** — Speed boosts, shields, and dabba multipliers
- **Leaderboards** — Compete for top delivery times
- **Mobile Optimized** — Touch controls and portrait/landscape support

## Tech Stack

- **Engine:** Godot 4.3+
- **Language:** GDScript
- **Target Platforms:** Android, iOS, Web, Windows, Linux, macOS

## Project Structure

```
DabbaDash/
├── assets/          # Sprites, audio, fonts, shaders
├── data/            # Level definitions, game config, save data
├── scenes/          # Game scenes (levels, UI, menus, player)
├── scripts/         # Core game logic, systems, components
├── tests/           # Unit and integration tests
├── project.godot    # Project configuration
└── export_presets.cfg  # Export templates per platform
```

## Getting Started

### Prerequisites

- Godot 4.3 or later ([download](https://godotengine.org/download))

### Running the Project

1. Clone the repository
2. Open `project.godot` in Godot
3. Press <kbd>F5</kbd> to run the main scene

### Building for Android

1. Install Android Build Template (Project → Export → Android → Manage Templates)
2. Configure keystore in Export Presets
3. Export → Android → Export Project

## Development

### Running Tests

```bash
godot --headless --script tests/run_tests.gd
```

### Code Style

- GDScript follows [official style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html)
- 4-space indentation, PascalCase for classes, snake_case for variables/functions

## License

MIT License — see [LICENSE](LICENSE) for details.

---

**Built with ❤️ using Godot Engine**