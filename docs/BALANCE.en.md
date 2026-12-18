# North Shore 86°F · Balance and playtesting

[简体中文](BALANCE.md) · English · [Play guide](../README.en.md)

## Evening clock

Five real seconds equal ten in-game minutes. A full evening from 16:00 to midnight takes four minutes if you only explore. Covering a shift costs the first two hours. Time also passes while using the thermostat or aiming a plunge. Decisions in menus and dialogue pause time. A chore must fit before midnight.

| Chore | Minutes |
| --- | ---: |
| Move a car | 30 |
| Plunge the toilet | 45 |
| Swap laundry | 60 |
| Wash, sweep or listen to music | 75 |
| Dinner with optional breakfast prep | 85 |
| Drain with a roommate | 90 |

Fatigue costs 1, 2, 3 and 5 per meter starting on days 1, 8, 21 and 31. Each full hour before 22:00 saves one point, down to zero. On day 31, sleeping at 19:00 costs 2 per meter. At 20:15 it costs 4. Listening to music for those 75 minutes gives a net difference of −1 health and +2 mood before caps. The overnight check comes before breakfast and the move-out choice. Zero on either meter ends the lease.

## Simulated results

Each cell shows the percentage reaching night 40 and the median score among finishers. A dash means no finishers. [The simulator](../tests/balance.gd) ran 21 strategies on three floors with 512 seeds each, for 32,256 leases. These are scripted playthroughs.

| Strategy | 101 | 201 | B01 |
| --- | --- | --- | --- |
| `casual` | 100.0% · 152 | 93.4% · 126 | 100.0% · 117 |
| `curtains` | 100.0% · 159 | 100.0% · 147 | 100.0% · 117 |
| `regular` | 100.0% · 182 | 100.0% · 184 | 100.0% · 174 |
| `planner` | 100.0% · 187 | 100.0% · 191 | 100.0% · 182 |
| `early` | 100.0% · 192 | 100.0% · 194 | 100.0% · 191 |
| `rush` | 75.6% · 46 | 32.6% · 38 | 0.0% · - |
| `no_help` | 100.0% · 187 | 100.0% · 191 | 0.0% · - |

Basic routines (`casual`) allow 90 real seconds for exploration per evening. With curtains and a breeze (`curtains`), 201 gains the most. Regular players allow 55 seconds. Planners and other active profiles allow 38 seconds. The early profile skips unnecessary laundry and sometimes music. The rush profile prioritizes AC, food and rest. The no-help profile never drains B01. The simulations leave the optional shared fan visit unused and model walking as one time allowance. They do not measure actual player speed or recognition of sounds.

A stay costs one favor per night for one or two nights. The preview and settlement use the host's temperature and fan. The shared fan never stacks with a personal one. Sleeping elsewhere avoids the basement penalties for those nights, while the carpet stays wet unless someone deals with it.

## Overnight effects

Costs and gains below are in health, then mood.

- **Heat above ground.** With AC off, each degree above 79°F at night costs one point from each meter. A fan or lingering cool air after a roommate shuts off the AC halves this loss, rounded up. The two effects cannot stack. Switching it off yourself leaves no residual cooling. The first AC start each evening gives +1 and +2 immediately. Keeping it on through bedtime gives another +1 to each. Getting caught costs 8 mood.
- **First night.** On 1F, 86°F costs 7 per meter from heat. Curtains and a breeze lower that to 82°F and a cost of 3, or 2 with a fan. On 2F, 89°F drops to 84°F, costing 3 with a fan. An open window during a party lets noise in. Earplugs cancel that penalty.
- **B01.** A dry room with AC off gives no extra recovery. If upstairs ran the blower during the day, turning it off before bed still costs 2 and 4. Earplugs reduce mood loss to 1. Overnight AC costs 3 and 9, or 3 and 3 with earplugs. Only one blower penalty applies. An advance agreement costs a favor and prevents daytime disturbance.
- **Water.** To dry a damp carpet, run the AC for 45 minutes or leave it on overnight. Floodwater requires two people to drain first. Asking once for free has a 55% chance of success. Spend a favor or cover a shift and come home two hours later tomorrow for guaranteed help. The first damp night costs an extra 3 and 7. Flooding adds 1 and 2. The maximum is 7 and 15.
- **Mess.** At 45, lose 4 and 2. At 75, lose 8 and 4. Mess grows after settlement, by 7 normally or 18 on each of Auntie's seven nights in Australia. The robot removes 7 a night. Starting clean without manual chores, the robot still leaves a net increase of 77 during that week. Sweeping removes 35.

## Cash, favors and actions

Start with $20. Another $12 arrives on days 8, 15, 22, 29 and 36 for a total of $80. Paying for all 14 duties across 40 days costs $140. A fan, robot, earplugs and flat containers cost $88 together. Buying everything and paying every fee requires at least 30 car moves. The first day guarantees a request. Each later day has a 48% chance, for 19.72 expected requests in total. Assuming independent daily requests, the chance of at least 30 is about 0.074%, even before accounting for payment timing and available time. At these prices, paying makes sense on a busy day or when a sloppy plunge would be costly.

| One action | Health | Mood | Other effects |
| --- | ---: | ---: | --- |
| Meal | +3 | +1 | Once a day. Can include breakfast prep |
| Music | +1 | +4 | Once a day |
| Wash your shirt | 0 | +2 | Before an interview, a clean shirt adds 5 mood at night, a dirty one costs 4. A laundry swap also gets the shirt washed and earns a favor next morning |
| Perfect / ordinary plunge | −1 / −3 | +2 / −3 | Both remove 8 mess. Pay $10 to skip duty instantly. Outstanding duty costs 10 mood that night |
| Move the car | −2 | 0 | +$5 and 1 favor |
| Drain the carpet | −2 | +2 | Helpers from another room also earn 1 favor |

**Breakfast risk.** Assume no cap and survival to breakfast. A small portion on your shelf guarantees 3 combined points. Borrowing space for one favor secures a large portion worth 6. A large portion on someone else's shelf has expected value 0.15 without a label, 3.4 with one and 6 while Auntie is away. The labeled option averages just 0.4 above a safe small portion, and losing it still costs 7 mood. There's no breakfast to pack on the last night.

## Reproduce

Timing errors are model assumptions. The three levels use standard deviations of 92, 68 and 44 milliseconds for plunging, applied to the game's needle speed and current green zone. Base risks for switching on AC while Auntie is home are 20%, 10% and 3.5%, adjusted for health warnings and tension. The playable game has no added random failure roll for these inputs.  It assumes most planners witness the shutoff. Test actual difficulty with new players.

In the CSV, `d30_pct` and `d40_pct` use all starts. For comparison, `mean30_all` and `mean40_all` count runs that fell short as zero. This convention leaves in-game scoring unchanged. `p10_finish` through `p90_finish` include only 40-night finishers. A dash means nobody finished. Purchase day is zero for non-buyers, so the mean includes them. Wet nights describe the whole house. Only B01 suffers the mildew cost.

From the repository root, run `./macos.sh balance` or `.\windows.cmd balance`. The script writes `test-results/balance.csv`. Both use the same Godot arguments. Add `--all` for all five rooms or use `--profiles=casual,planner` to select strategies manually.

```sh
godot --headless --path . --script tests/balance.gd -- --variants --probes --first=2500 --runs=512
```

Run `lean tests/Balance.lean` for [arithmetic checks](../tests/Balance.lean) covering fatigue, task time, cooling, money and breakfast. With sustained flooding and three previous wet nights, a B01 tenant sleeping at home loses at least 15 mood to mildew. Even giving every applicable positive action and breakfast their maximum, mood falls by at least one on a non-interview day. Sleeping at a host's place falls outside this bound. The proof covers those assumptions. [Lease tests](../tests/lease_test.gd) check corresponding game values.
