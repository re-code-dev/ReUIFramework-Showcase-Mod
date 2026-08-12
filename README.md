# Re:UI Showcase

The official reference and demonstration mod for the **Re:UI framework**, built for **Project Zomboid Build 42**.

Re:UI Showcase presents the framework's controls, layouts, themes, animations, notifications, and window system in one interactive in-game application. It is both a visual playground for players and a practical implementation reference for Project Zomboid mod developers.

> **Current version:** 0.1.0  
> **Target:** Project Zomboid Build 42  
> **Required mod:** Re:UI (`ReUI`)

## About the mod

Re:UI Showcase is a developer-focused example mod. Its main purpose is to demonstrate how a complete Re:UI application can be structured, styled, and integrated into Project Zomboid.

It does not add new maps, items, professions, or survival mechanics. Some included examples replace selected vanilla interface classes to explore how existing Project Zomboid windows can be recreated with Re:UI.

## Features

- Responsive showcase window with sidebar navigation
- Dashboard with interactive cards and controls
- Component gallery organized into ten categories
- Settings screen built with a property grid
- Live theme editor with accent-color preview
- Window and alert demonstrations
- Toast and notification showcase
- Animation showcase
- Keyboard-accessible command palette
- Reference implementations of selected vanilla Project Zomboid interfaces

## Component gallery

The showcase currently includes working examples of:

- **Buttons:** primary, secondary, success, warning, danger, ghost, and disabled states
- **Inputs:** text box, number box, dropdown, slider, checkbox, and switch
- **Display:** labels, typography, dividers, and progress bars
- **Structures:** list view and tree view
- **Navigation:** breadcrumbs, pagination, and context menus
- **Feedback:** avatars, skeleton loaders, loading spinners, and toast messages
- **Pickers:** multi-select, date picker, time picker, and command palette
- **Data:** sortable tables and draggable split panels
- **More:** search box, progress rings, and timelines
- **Data visualization:** bar charts and asset browser

## Included interface examples

The source also contains Re:UI-based implementations for the following Project Zomboid interfaces:

- Generator information window
- Alarm clock dialog
- Bomb timer dialog
- Digital code dialog
- Monitor settings confirmation dialog
- BBQ information window
- Fitness window

These implementations are development examples. Several were created against the vanilla Build 42.20 Lua API and have not yet been fully verified in every in-game situation. Use them with care and report any incompatibilities you encounter.

## Installation

### Steam Workshop

1. Subscribe to **Re:UI**.
2. Subscribe to **Re:UI Showcase**.
3. Start Project Zomboid and open the **Mods** menu.
4. Enable both `ReUI` and `ReUIShowcase`.
5. Make sure Re:UI loads before Re:UI Showcase.

### Manual installation

1. Download or clone this repository.
2. Place the `ReUI` project folder in your Project Zomboid mods directory:

   ```text
   C:\Users\<YourName>\Zomboid\mods\
   ```

3. Install the separate **Re:UI framework** mod in the same mods directory.
4. Start Project Zomboid and enable `ReUI` and `ReUIShowcase` in the **Mods** menu.

The included `42` directory follows Project Zomboid's versioned mod structure.

## Usage

Start or load a game after enabling both mods.

| Key | Action |
| --- | --- |
| `F7` | Open or close Re:UI Showcase |
| `Insert` | Open or close the command palette |

The command palette provides quick actions for opening the showcase and navigating directly to Dashboard, Components, Settings, or Theme Editor.

## Showcase sections

| Section | Purpose |
| --- | --- |
| Dashboard | Overview and interactive framework demonstrations |
| Components | Full component gallery with categorized tabs |
| Settings | Property-grid example with application, interface, and appearance options |
| Theme Editor | Live editing and preview of the primary accent color |
| Windows | Window manager and alert examples |
| Notifications | Toast and notification examples |
| Animations | Interactive animation demonstrations |

## Project structure

```text
ReUI/
├── 42/
│   ├── media/lua/client/ReUIShowcase/
│   │   ├── animations/      # Animation demonstrations
│   │   ├── app/             # Main application window and navigation
│   │   ├── components/      # Component gallery
│   │   ├── dashboard/       # Dashboard page
│   │   ├── examples/        # Vanilla interface reference implementations
│   │   ├── notifications/   # Notification showcase
│   │   ├── settings/        # Settings and property-grid examples
│   │   ├── themes/          # Live theme editor
│   │   ├── windows/         # Window demonstrations
│   │   └── Bootstrap.lua    # Entry point and keyboard shortcuts
│   ├── icon.png
│   ├── mod.info
│   └── poster.png
└── ROADMAP.md
```

## For developers

Re:UI Showcase is intended to be read alongside the Re:UI framework source. Each page demonstrates how components are instantiated, configured, added to a parent, laid out, and connected to events.

A minimal Re:UI component follows this general pattern:

```lua
require "ReUI/components/ReUIButton"

local button = ReUIButton:new(20, 20, 160, 32, "Click me", nil, function()
    print("Re:UI button clicked")
end)

button:setVariant("primary")
button:initialise()
button:instantiate()
parent:addChild(button)
```

When using this repository as a reference:

- Add `require=ReUI` to your mod's `mod.info` when your mod depends on the framework.
- Require only the Re:UI modules your interface actually uses.
- Keep application code separate from reusable framework code.
- Test layouts with different resolutions and UI scale settings.
- Treat the vanilla replacement examples as experimental until verified in-game.
- Depend on the Re:UI framework itself, not on Re:UI Showcase, unless you explicitly need showcase code.

## Compatibility

Re:UI Showcase currently declares compatibility with **Project Zomboid Build 42**. Development targets **Build 42.20**.

Build 41 is not supported by the included versioned mod directory. Later unstable builds may introduce Lua API changes that affect the experimental vanilla interface replacements.

## Troubleshooting

If the showcase does not open with `F7`:

1. Confirm that both `ReUI` and `ReUIShowcase` are enabled.
2. Confirm that you are running Project Zomboid Build 42.
3. Restart the game after changing the active mod list.
4. Check `console.txt` for messages beginning with `[Re:UI Showcase]`.
5. Remove outdated duplicate installations from other mod directories.

The default Windows log location is:

```text
C:\Users\<YourName>\Zomboid\console.txt
```

## Bug reports

Please include the following information when reporting a problem:

- Project Zomboid version and branch
- Re:UI version
- Re:UI Showcase version
- Single-player or multiplayer
- Other installed UI mods
- Relevant errors from `console.txt`
- Clear reproduction steps
- Screenshot or video for visual issues

## Development status

Re:UI Showcase is under active development. The main showcase application is currently the highest-priority milestone on the road to Re:UI 1.0. Future plans include additional components, more Project Zomboid interface examples, developer documentation, debugging tools, profiling tools, and hot reload support.

See [ROADMAP.md](ROADMAP.md) for the current development roadmap.

## Contributing

Contributions, fixes, and new showcase examples are welcome.

Please keep contributions focused and ensure that each example clearly demonstrates a Re:UI component, layout, or integration pattern. Visual changes should include screenshots where possible.

## License

No license file is currently included in this repository. Unless a license is added, all rights remain with the copyright holder and the source may not automatically be copied, redistributed, or included in other projects.

## Disclaimer

Re:UI Showcase is an independent community project and is not affiliated with or endorsed by The Indie Stone.
