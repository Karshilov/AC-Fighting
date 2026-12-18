# North Shore 86°F · AC-Fighting

[简体中文](README.md) · English

Chicago's North Shore, midsummer. It's 86°F inside. Your landlady is doing yoga in the living room. Between you and sweet relief stand 2.1 seconds.

A single-player, first-person game about surviving a summer in a shared house. Move out after night 30 or stay for a different ending on night 40. Your score is health plus mood, up to 200. If either reaches zero, you move out early.

## Switch languages

The game starts in Simplified Chinese. Choose **设置 / Settings** on the title screen or in the Esc pause menu. Select **English** or press **2**. Press **1** for **简体中文** and Esc to return. Menus, maps, signs and past chat messages update immediately. Switching costs no time and saves your preference in `settings.cfg` next to your lease.

## Play on Mac

Open a terminal in the repository and run `./macos.sh play`. If extracting a ZIP dropped the executable bit, use `bash macos.sh play`.

```sh
./macos.sh editor   # Open the project in Godot, then press F5
./macos.sh test     # Check rules, saves, interactions and maps in both languages
./macos.sh build    # Test first, then create build/AC-Fighting.app and NOTICE.txt
open build/AC-Fighting.app
```

The game uses [Godot 4.6.3 Standard](https://godotengine.org/download/archive/4.6.3-stable/) and GDScript. The script looks for `.tools/Godot.app`, then `/Applications/Godot.app`, then `godot` on PATH. If none is installed, it downloads the official universal build into `.tools/`. To select an existing executable, set `GODOT`.

```sh
GODOT="/Applications/Godot.app/Contents/MacOS/Godot" ./macos.sh play
```

The macOS preset targets Apple Silicon and Intel. Local builds use an ad hoc signature without Apple notarization. You can play directly from source. Before distribution, review [Godot's macOS export guide](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_macos.html). The bundle ID `games.acfighting.northshore` is for development.

## Play on Windows

On Windows x64, double-click `windows.cmd` or choose a command in PowerShell. The script uses PowerShell, curl.exe and tar.exe to install portable Godot under `.tools/`.

```powershell
.\windows.cmd play
.\windows.cmd editor
.\windows.cmd test
.\windows.cmd build
```

The Windows build produces an unsigned `build/AC-Fighting.exe` and a `build/AC-Fighting-Windows.zip` with license notices.

On both platforms, only `build` needs export templates. If missing, the script downloads the official archive (about 1.26 GB), verifies it and extracts just the files for your platform. On Mac, templates go in `~/Library/Application Support/Godot/export_templates/4.6.3.stable/`. Downloads come from Godot's GitHub releases. See [tools/godot.cfg](tools/godot.cfg) for the pinned version and SHA-512 checksums. Playing requires neither export templates nor Lean.

## Controls and saves

Draw a random key or choose a room. Exploring is free. Most days give you three action slots. Face your own bed and press E to turn in. Each completed action saves automatically. Continuing puts you back in your bedroom. Confirming a new room overwrites your current lease on that computer.

- macOS saves to `~/Library/Application Support/AC-Fighting/lease_v1.save`.
- Windows saves to `%APPDATA%\AC-Fighting\lease_v1.save`.

| Input | Action |
| --- | --- |
| WASD and mouse | Walk and look around |
| E or left click | Interact with a nearby object |
| Hold left click at the thermostat | Hold for 2.1 seconds to start the AC. Let go early to admire the painting if Auntie turns around |
| Q at the thermostat | Spend a favor to get cover from a roommate |
| Space or left click | Plunge as the needle crosses the green zone |
| Tab or M | Toggle the house map |
| Q / E, left / right arrows or wheel on the map | Preview floors. You can also click floor tabs |
| H on the map | Toggle labels |
| P, B, Esc | House chat, shop, back or pause |
| Arrows, R, Space at the fridge | Move, rotate and confirm your container |
| Number keys or mouse | Select a menu option |

## Life in the house

Nightly fatigue costs 1, 2, 3 and 5 points from each meter starting on days 1, 8, 21 and 31. Each unused slot offsets up to 2 fatigue. Check your bed to see the expected changes, their causes and warnings about an early move-out. Breakfast applies after the overnight check.

Your own shelf fits a safe small breakfast. Borrow space for a large one or risk using someone else's shelf. Labeling the box makes it less likely to get tossed. When Auntie visits Australia, nobody polices the fridge, but the robot vacuum can't keep up with the mess. Upstairs, experiment with curtains and evening breezes. In B01, try arranging a quiet night in advance.

The [design notes](docs/DESIGN.en.md) cover mechanics and ideas. The [balance report](docs/BALANCE.en.md) explains the numbers and simulations. Both contain spoilers.

## Map and HUD

Tab opens the current floor. The red arrow shows your position and facing direction. A gold key marks your room. Hover over a place on the right to locate it. Previewing floors costs no time and leaves you where you are. The basement map shows flooding but keeps the whereabouts of Auntie and your roommates secret.

The top left shows health, mood, slots, cash and favors. Changes flash green for gains and red for setbacks. A warning appears at 25 health or mood and below. Check the bed for nighttime temperature and expected losses.

## Three floors

| Floor | Rooms and fixtures |
| --- | --- |
| 2F | 201 Studio, 202 Stars, bathroom and reading nook. Sunny afternoons are hotter up here |
| 1F | 101 Garden, 102 Piano, bathroom, open kitchen, living room and front door. The thermostat sits between the kitchen and living room |
| B1 | B01 Audio, laundry, central blower and storage. One tenant, with a view of the driveway |

The stairs are on the west side. On 1F, take the south entrance near the island to go up or the north entrance by the kitchen to go down. Either bathroom counts for duty. The HUD shows the local temperature. The bed shows the bedroom forecast for tonight.

Try 2F first. Find the binder clip on the sill and see how weather and curtains affect your room. Then try B01 and listen to the blower. Day 2 brings showers, day 5 a storm. Weather varies after that.

Press P for messages. After a storm, ask for help or volunteer to help B01. With both people present, face the carpet in B01 and press E to drain it. The carpet stays damp. Run the AC through another action that costs a slot or keep it on overnight. Check the bed to see the costs.

## First night

Listen for the yoga mat. Wait until Auntie looks away before touching the thermostat. Move a roommate's car and the gas money will bring your starting budget up to the price of a fan. If you're on toilet duty, use your last slot to plunge or pay $10 and spend the time making dinner.

## Project layout

The game uses the Compatibility renderer. [main.tscn](main.tscn) builds the house at runtime. Press F5 in the editor to see it.

| Path | Responsibility |
| --- | --- |
| [scripts/main.gd](scripts/main.gd) | Movement, line of sight, warnings, interaction, menus and saving |
| [scripts/lease.gd](scripts/lease.gd) | Events, action rules, overnight settlement and save fields |
| [scripts/world/](scripts/world/) | `house.gd` builds floors, stairs and rain effects. `interior.gd` creates people and furniture |
| [scripts/map/](scripts/map/) | `floor_plan.gd` caches geometry, `furniture.gd` draws furnishings and `map_view.gd` overlays live state |
| [scripts/ui/](scripts/ui/) | `hud.gd` draws the bilingual interface. `stickers.gd` provides vector icons |
| [scripts/i18n/](scripts/i18n/) | `language.gd` handles preferences and messages. `english.gd` maps Chinese source strings to English |
| [scripts/sound.gd](scripts/sound.gd) | Synthesized sound cues |
| [tests/](tests/) | Rules, scenes, simulations and optional Lean proofs |
| [tools/](tools/) | Engine pins, checksums and the notice generator |

For new furniture, register the placement with `plan.place()` and add its overhead artwork. The game uses system fonts. Keep both languages and format placeholders in sync. Write commit messages in English. Both platform scripts test both languages. Reproduce the balance study with `./macos.sh balance` or `.\windows.cmd balance`. For screenshots, run Godot with a display.

```sh
godot --path . --script tests/scene.gd -- --test --capture
godot --path . --script tests/scene.gd -- --test --capture --english
```

Test saves, screenshots and simulation CSVs go into `test-results/`, separate from player saves. The engine, import cache, builds, test output and personal signing files stay out of Git.

## Scope and credits

This is a single-player prototype. You can ask a roommate for cover, move a car at the front door and hear from Uncle through events and messages. There is no online play, matchmaking or payment system.

Project code generates the house, characters and sounds. Real events inspired the story. Characters and dialogue are fictional. The engine uses the [Godot MIT license](https://godotengine.org/license/). Include `build/NOTICE.txt` when sharing builds.
