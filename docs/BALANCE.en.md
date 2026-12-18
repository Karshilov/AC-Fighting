# North Shore 86°F · Balance and playtesting

[简体中文](BALANCE.md) · English · [Play guide](../README.en.md)

**Try 201 first, then B01.** Upstairs, use curtains, evening breezes and well-timed AC. Downstairs, coordinate drainage and blower use. Both routes can reach night 30. The last ten nights reward preparation.

Your move-out score is health plus mood, up to 200. Either meter hitting zero forces an early departure. The following figures come from scripted play. Human timing and the cost of finding your way around still need playtesting.

## Strategies by floor

Each strategy ran 512 times per floor. Every run that reached night 30 chose to stay. Both survival rates use all starts as the denominator. Score medians include only players who completed night 40.

| Strategy | 1F nights 30 / 40 | 2F nights 30 / 40 | B01 nights 30 / 40 | Median final score, 1F / 2F / B01 |
| --- | --- | --- | --- | --- |
| Basic chores, no purchases | 99.6% / 89.5% | 95.7% / 50.6% | 100% / 99.4% | 88 / 66 / 96 |
| Add curtains and open the window on breezy nights | 100% / 99.0% | 99.6% / 85.4% | 100% / 99.4% | 113 / 86 / 96 |
| Regular meal prep and favors | 100% / 100% | 100% / 100% | 100% / 100% | 176 / 173 / 166 |
| Skilled planning | 100% / 100% | 100% / 100% | 100% / 100% | 186 / 188 / 179 |
| Skilled planning with early sleep when possible | 100% / 100% | 100% / 100% | 100% / 100% | 191 / 191 / 191 |

Upstairs, 259 basic runs lasted 40 nights. With two free habits, that rose to 437. This strategy decides whether to turn on AC based on bedroom temperature, so curtains can also change the day's action order. Even for a fixed script, 50.6% in 512 runs has sampling error. Under an independent Bernoulli approximation, the 95% margin is about ±4.3 percentage points.

**Three questions for human playtests.** Skilled strategies survive easily. Is chasing a high score challenging enough? Upstairs is much harder for a player doing basic chores, especially without curtains. Will players discover the clip? Early sleepers have similar median scores across floors, but the simulation skips stair climbing and the physical timing of letting go. Watch whether players save slots and know to ask for help in chat after a storm.

## Overnight settlement

The game totals bedroom temperature, fatigue, mess, duty, interviews, noise and other effects, then applies health and mood together. If either reaches zero, breakfast comes too late. On nights 30 and 40, scoring follows settlement. Moving out skips breakfast. The bedside preview lists causes and shows capped results. If a roommate is still reacting, listen first and decide again.

| Night | 1–7 | 8–20 | 21–30 | 31–40 |
| --- | ---: | ---: | ---: | ---: |
| Fatigue per meter with all slots spent | 1 | 2 | 3 | 5 |
| One slot left | 0 | 0 | 1 | 3 |
| Two slots left | 0 | 0 | 0 | 1 |

Each unused slot reduces tonight's fatigue by 2, down to zero. Early sleep cannot grant extra recovery or bank slots for tomorrow. In the final ten nights, spending the last slot on music instead of sleeping leaves you with 1 less health and 2 more mood, before the cap of 100. Check which meter is at risk.

Costs and gains below are in health, then mood.

- **Heat above ground.** With AC off, each degree above 79°F at night costs one point from each meter. A fan or lingering cool air after a roommate shuts off the AC halves this loss, rounded up. The two effects cannot stack. Switching it off yourself leaves no residual cooling. Turning AC on gives +1 and +2 immediately. Keeping it on through bedtime gives another +1 to each. Getting caught costs 8 mood and still spends a slot.
- **First night.** On 1F, 86°F costs 7 per meter from heat. Curtains and a breeze lower that to 82°F and a cost of 3, or 2 with a fan. On 2F, 89°F drops to 84°F, costing 3 with a fan. An open window during a party lets noise in. Earplugs cancel that penalty.
- **B01.** A dry room with AC off gives no extra recovery. If upstairs ran the blower during the day, turning it off before bed still costs 2 and 4. Earplugs reduce mood loss to 1. Overnight AC costs 3 and 9, or 3 and 3 with earplugs. Only one blower penalty applies. An advance agreement costs a favor and prevents daytime disturbance.
- **Water.** To dry a damp carpet, run the AC through another action that costs a slot or leave it on overnight. Floodwater requires two people to drain first. Asking once for free has a 55% chance of success. Spend a favor or promise one of tomorrow's slots for guaranteed help. The first damp night costs an extra 3 and 7. Flooding adds 1 and 2. The maximum is 7 and 15.
- **Mess.** At 45, lose 4 and 2. At 75, lose 8 and 4. Mess grows after settlement, by 7 normally or 18 on each of Auntie's seven nights in Australia. The robot removes 7 a night. Starting clean without manual chores, the robot still leaves a net increase of 77 during that week. Sweeping removes 35.

## Cash, favors and actions

Start with $20. Another $12 arrives on days 8, 15, 22, 29 and 36 for a total of $80. Paying for all 14 duties across 40 days costs $140. A fan, robot, earplugs and flat containers cost $88 together. Buying everything and paying every fee requires at least 30 car moves. The first day guarantees a request. Each later day has a 48% chance, for 19.72 expected requests in total. Assuming independent daily requests, the chance of at least 30 is about 0.074%, even before accounting for payment timing and slots. At these prices, paying makes sense on a busy day or when a sloppy plunge would be costly.

| One action | Health | Mood | Other effects |
| --- | ---: | ---: | --- |
| Meal | +3 | +1 | Once a day. Can include breakfast prep |
| Music | +1 | +4 | Once a day |
| Wash your shirt | 0 | +2 | Before an interview, a clean shirt adds 5 mood at night, a dirty one costs 4. A laundry swap also gets the shirt washed and earns a favor next morning |
| Perfect / ordinary plunge | −1 / −3 | +2 / −3 | Both remove 8 mess. Pay $10 to skip duty without using a slot. Outstanding duty costs 10 mood that night |
| Move the car | −2 | 0 | +$5 and 1 favor |
| Drain the carpet | −2 | +2 | Helpers from another room also earn 1 favor |

**Breakfast risk.** Assume no cap and survival to breakfast. A small portion on your shelf guarantees 3 combined points. Borrowing space for one favor secures a large portion worth 6. A large portion on someone else's shelf has expected value 0.15 without a label, 3.4 with one and 6 while Auntie is away. The labeled option averages just 0.4 above a safe small portion, and losing it still costs 7 mood. There's no breakfast to pack on the last night.

**Item value.** Count the trips an item saves. Skilled 1F runs with a fan averaged 16.4 nights of AC, compared with 27.1 without one. Median final scores were 186 and 190, respectively. The robot mattered more in B01. Skipping it lowered the skilled median from 179 to 170. Changing one purchase also changes car moves, toilet duty and favors. These differences depend on the strategy.

## Reproducing the results

The sample uses 101, 201 and B01. There are 21 strategies × 3 rooms × 512 seeds, or 32,256 leases. Bedrooms on the same floor share the same numbers. The five rows above correspond to `casual`, `curtains`, `regular`, `planner` and `early`.

The [simulator](../tests/balance.gd) directly calls the lease logic for actions, roommate reactions, bedtime and renewal. Daily seeds separate skill and event randomness. Breakfast draws are aligned so a mistake doesn't change all future weather.

- Basic players prioritize urgent tasks, do duty, eat, clean at 45 mess and request help in B01. They skip the fan and never spend favors on AC.
- Regular players buy items, spend favors and attempt breakfast prep with a 65% chance of fitting it safely.
- Skilled planners fit food safely, clean ahead and negotiate AC restarts.
- Early sleepers skip laundry done just to fill slots. They skip music at 75 mood or above when the carpet doesn't need drying.

Timing errors are model assumptions. The three levels use standard deviations of 92, 68 and 44 milliseconds for plunging, applied to the game's needle speed and current green zone. Base risks for switching on AC during yoga are 20%, 10% and 3.5%, adjusted for health warnings and tension. The playable game has no added random failure roll for these inputs. The model skips walking, camera control, repeated attempts and real time spent waiting for a roommate. It assumes most planners witness the shutoff. Test actual difficulty with new players.

In the CSV, `d30_pct` and `d40_pct` use all starts. For comparison, `mean30_all` and `mean40_all` count runs that fell short as zero. This convention leaves in-game scoring unchanged. `p10_finish` through `p90_finish` include only 40-night finishers. A dash means nobody finished. Purchase day is zero for non-buyers, so the mean includes them. Wet nights describe the whole house. Only B01 suffers the mildew cost.

From the repository root, run `./macos.sh balance` or `.\windows.cmd balance`. The script writes `test-results/balance.csv`. Both use the same Godot arguments. Add `--all` for all five rooms or use `--profiles=casual,planner` to select strategies manually.

```sh
godot --headless --path . --script tests/balance.gd -- --variants --probes --first=2500 --runs=512
```

Optionally run `lean tests/Balance.lean`. The [Lean 4.24 proofs](../tests/Balance.lean) cover the early-sleep cap, cooling and fan rounding, the long-term flooding bound, breakfast expectations and the budget threshold. [Rule tests](../tests/lease_test.gd) check corresponding in-game values. The formal guarantees apply only to the modeled assumptions.

For example, leave B01 flooded after the day 5 storm. From day 8, mildew costs at least 15 mood nightly. Even allowing 10 mood from three actions and 2 at breakfast, fatigue takes at least 2. Skipping an action saves at most 2 fatigue and lowers the action gain bound too. The net loss is at least 5 per day except for a possible 5-point clean-shirt bonus on interview nights. Days 8 through 31 span 24 nights and four interviews, a loss of at least 100 mood. This route cannot reach the morning of day 32 with positive mood.
