# North Shore 86°F · AC-Fighting

[简体中文](README.md) · English

Midsummer on Chicago’s North Shore. Auntie hands you the keys and says, “Make yourself at home.” That night it’s 86°F indoors. You ask her about the AC.

A single-player, first-person game about surviving a summer in a shared house. Move out after night 30 or stay for a different ending on night 40. Your score is health plus mood, up to 200. If either reaches zero, you move out early.

## Switch languages

The game starts in Simplified Chinese. Choose **设置 / Settings** on the title screen or in the Esc pause menu. Select **English** or press **2**. Press **1** for **简体中文** and Esc to return. Menus, maps, signs and past chat messages update immediately. Switching costs no time and saves your preference in `settings.cfg` next to your lease.

## Play on Mac

Open a terminal in the repository and run `./macos.sh play`. If extracting a ZIP dropped the executable bit, use `bash macos.sh play`.

```sh
./macos.sh editor   # Open the project in Godot, then press F5
./macos.sh test     # Check rules, saves, interactions and maps in both languages
./macos.sh build    # Test first, then create build/AC-Fighting.app, NOTICE.txt and PLAYTEST.txt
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

The Windows build produces an unsigned `build/AC-Fighting.exe` and a `build/AC-Fighting-Windows.zip` with license notices and a bilingual playtest guide.

On both platforms, only `build` needs export templates. If missing, the script downloads the official archive (about 1.26 GB), verifies it and extracts just the files for your platform. On Mac, templates go in `~/Library/Application Support/Godot/export_templates/4.6.3.stable/`. Downloads come from Godot's GitHub releases. See [tools/godot.cfg](tools/godot.cfg) for the pinned version and SHA-512 checksums. Playing requires neither export templates nor Lean.

## Controls and saves

Draw a key or choose a room. You get home at 16:00, or 18:00 after covering a shift. One real second advances one game minute. A full evening gives you eight minutes to explore if you skip chores. Time passes while walking, waiting, reaching for the thermostat and aiming the plunger. The map, chat, menus, fridge puzzle and story scenes pause the clock. Buttons show extra chore time. After a chore, check how much time passed and whether the AC or carpet changed. Tasks that would run past midnight are disabled. Click one to see why.

Press E by your bed or an invited sleeping mat to turn in early. Midnight ends the evening automatically, with a conversation on the first night. Actions, pausing and every 15 game minutes trigger a save. Continuing returns you to your bedroom. Old saves convert remaining slots into evening time. Confirming a new room replaces your current lease.

- macOS saves to `~/Library/Application Support/AC-Fighting/lease_v1.save`.
- Windows saves to `%APPDATA%\AC-Fighting\lease_v1.save`.

| Input | Action |
| --- | --- |
| WASD and mouse | Walk and look around |
| E or left click | Interact, slide your door, knock or advance dialogue. Esc skips a scene |
| Hold left click at the thermostat | Hold for 2.1 seconds to start the AC. Let go early to admire the painting if Auntie turns around |
| Q at the thermostat | Spend a favor for cover on ordinary days. When Auntie guards the switch, book cover first and operate it yourself on cue |
| R at the thermostat | Join a pick and roll when invited. Take the switch or call Auntie over. Press P to enlist a lookout before the first try |
| Space or left click | Plunge as the needle crosses the green zone |
| Tab or M | Toggle the house map |
| Q / E, left / right arrows or wheel on the map | Preview floors. You can also click floor tabs |
| H on the map | Toggle labels |
| P, B, Esc | Phone (chat, journal and delivery), shop, back or pause |
| Arrows, R, Space at the fridge | Move, rotate and confirm your container |
| Number keys or mouse | Select a menu option |

## Get to know the housemates

On your first night, ask the roommate in the lounge for news. Tomorrow they might be in their room. Face the door and press E to knock and pick up where you left off. Say hello as often as you like. One heart-to-heart per night costs 30 game minutes once you choose a reply.

Look beside the fruit bowl in the kitchen. Press E on a glint to inspect a find, then P to check the house journal. Save the number on the receipt to order $12 beef noodles on a busy night. If you join a one-night invitation in chat, check back tomorrow for the follow-up.

## Meter watch and roommate chat

Press **P** for messages on the left and your meter and actions on the right. Purple bubbles are for roommates only. Scroll with the wheel or arrow keys. On ordinary evenings, ask for a free lookout to get an earlier warning on your first attempt.

If Auntie brings a chair to the thermostat, she'll stay all evening. In roommate chat, spend a favor or cover a morning shift to arrange one distraction. Allow 15 game minutes. Press **E** at the thermostat, then **Q**. Wait for the chime and countdown. Within five seconds, hold left click or E for 2.1 uninterrupted seconds. Esc or a timeout uses up the attempt.

### Who takes the heat tonight?

Try it on night one. Press **P** to enlist a lookout, then **E → R** at the thermostat. Take the switch yourself or distract Auntie for a volunteer. When the signal sounds, hold E or left click for 2.1 seconds at the switch, or tap once to call her over. You get one free attempt on nights with an invitation. Backing out after choosing roles uses it up. Guard nights still require a booking.

Open **Team plays** from pause or the ending screen to see who helped on the last play, who is on Auntie's radar and five hidden achievements for this lease. Each catch adds one personal mark. A clean night clears one. A familiar face attracts her attention faster at the switch and buys extra time as a distraction.

## Life in the house

Nightly fatigue costs 1, 2, 3 and 5 points from each meter starting on days 1, 8, 21 and 31. Each full hour before 22:00 saves one point of fatigue, down to zero. Check your bed to see the expected changes, their causes and warnings about an early move-out. Breakfast applies after the overnight check.

Your own shelf fits a safe small breakfast. Borrow space for a large one or risk using someone else's shelf. Labeling the box makes it less likely to get tossed. When Auntie visits Australia, nobody polices the fridge, but the robot vacuum can't keep up with the mess. Upstairs, experiment with curtains and evening breezes. In B01, try arranging a quiet night in advance.

Watch chat on days 3–6 for a fan delivery. Knock at the room named in chat. Spend one or two favors to stay that many nights, once per lease. Look for a mat and a shared fan. The bedtime preview uses the host room’s temperature.

The [design notes](docs/DESIGN.en.md) cover mechanics and ideas. The [balance report](docs/BALANCE.en.md) explains the numbers and simulations. Both contain spoilers.

## Map and HUD

Tab opens the current floor. The red arrow shows your position and facing direction. A gold key marks your room. Hover over a place on the right to locate it. Previewing floors costs no time and leaves you where you are. The basement map shows flooding but keeps the whereabouts of Auntie and your roommates secret.

The top left shows health, mood, time, cash and favors. Changes flash green for gains and red for setbacks. A warning appears at 25 health or mood and below. Check the bed for nighttime temperature and expected losses.

## Three floors

| Floor | Rooms and fixtures |
| --- | --- |
| 2F | 201 Studio, 202 Stars, bathroom and reading nook. Sunny afternoons are hotter up here |
| 1F | 101 Garden, 102 Piano, bathroom, open kitchen, living room and front door. The thermostat sits between the kitchen and living room |
| B1 | B01 Audio, laundry, central blower and storage. One tenant, with a view of the driveway |

The stairs are on the west side. On 1F, take the south entrance near the island to go up or the north entrance by the kitchen to go down. Either bathroom counts for duty. The HUD shows the local temperature. The bed shows the bedroom forecast for tonight.

Try 2F first. Find the binder clip on the sill and see how weather and curtains affect your room. Then try B01 and listen to the blower. Day 2 brings showers, day 5 a storm. Weather varies after that.

Press P for messages. After a storm, ask for help or volunteer to help B01. With both people present, face the carpet in B01 and press E to drain it. The carpet stays damp. Run the AC for a total of 45 minutes or keep it on overnight. Check the bed to see the costs.

## First night

Find the sunburst clock in the living room. Listen for the mat, spoon, broom and footsteps. When they fall quiet, watch where Auntie looks. The upstairs hall has a pendulum clock. A digital clock hangs over the laundry downstairs. Moving a car pays the $5 you need to afford a fan. If you turn off the AC, you can restart it. Only the first start each evening gives an immediate boost. Save 45 minutes for toilet duty or pay $10.

## Playtest feedback

Share the [bilingual playtest guide](docs/PLAYTEST.txt) with the game. Open **Playtest notes** from pause or the ending screen. Copy the summary with the version, room, day and results on guard nights. Add an experience you loved or found confusing, then share it with whoever invited you. The game sends nothing automatically. Existing leases work. Guard and curtain statistics begin on the day of the update.

## Project layout

The game uses the Compatibility renderer. [main.tscn](main.tscn) builds the house at runtime. Press F5 in the editor to see it.

| Path | Responsibility |
| --- | --- |
| [scripts/main.gd](scripts/main.gd) | Movement, line of sight, warnings, interaction, menus and saving |
| [scripts/lease.gd](scripts/lease.gd) | Events, action rules, overnight settlement and save fields |
| [scripts/power_watch.gd](scripts/power_watch.gd) and [house_chat.gd](scripts/house_chat.gd) | Meter checks, guard duty, cover arrangements and messages |
| [scripts/house_stories.gd](scripts/house_stories.gd) and [conversations.gd](scripts/conversations.gd) | Roommate memories, branching conversations, one-night invitations and keepsakes |
| [scripts/world/](scripts/world/) | Rooms and furniture, three clocks, Auntie’s routine, tenant models and door access |
| [scripts/map/](scripts/map/) | `floor_plan.gd` caches geometry, `furniture.gd` draws furnishings and `map_view.gd` overlays live state |
| [scripts/ui/](scripts/ui/) | `hud.gd` draws the bilingual interface. `stickers.gd` provides vector icons |
| [scripts/i18n/](scripts/i18n/) | `language.gd` handles preferences and messages. `english.gd` maps Chinese source strings to English |
| [scripts/sound.gd](scripts/sound.gd) | Original synthesized music, action cues and positional audio |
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
