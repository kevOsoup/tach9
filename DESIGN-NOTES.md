# Design notes (branch v137-terra, build v139+)

## Run types (the four things a system card offers)
| Run | Engine | Goal | Pays | Stakes |
|---|---|---|---|---|
| Trade | ship | reach the gate | credits, crates, cargo | lose the run |
| Attack | ship | reach the gate with a pursuer | credits, Legend (planned: crew) | lose the run |
| Survey | planet | fill progress to 100% | **Data** (kept even on failure) | none; repeat surveys pay 30% less each (floor 25%) |
| Terraform | planet | fill progress to 100% | credits, Alloy, world counts toward the Exodus Gate | fail or abandon = world destroyed; win = settlers stay |
| Exodus (gate) | ship | all three phases in one | next constellation | as before |

Terraform is greyed out until the system has at least one cleared run and enough crew aboard.

## Planet engine (G.terra; G.survey for Survey)
- Same five tile families as ship runs: Radiation, Pressure, Water, Temperature, Oxygen. Gravity = Hull gauge (left), Oxygen = Fuel gauge (right).
- Hazards from the right: comet, swarm, eruption (damage Gravity), storm, surge (drain Oxygen), seed (refills Oxygen).
- Planet layers are driven by what you match (`G.tl`), plus progress as the base. Frame/background colours follow planet state (`terraFrame`, `drawTerraBG`); Survey uses a cool-blue palette.
- Survey swaps the Credits tile for the Data tile (`skinTerra(on, survey)` mutates `BUCKS_DEF`/`ICONS[BUCKS]`; `skinTerra(false)` restores).
- Overdrive and the pursuer gap are off in planet runs.

## Tach vial retired
- Overdrive "Slow time" now costs fuel (`SLOW_FUEL`, 8; Reserve cell relic: -4). Old vials are refunded as 4 Alloy each (`ensureStation`).
- Dormant: Tach drive room still gates Overdrive; `Tach 9` is still the title/working name (`GAME_NAME`).

## Planet upgrades, subsystems, events (v140)
- Sensors room = planet side. Five rows (Radiation, Pressure, Water, Temperature, Oxygen), ranks 0-4 bought with Data (12/28/48/75), highest rank = Sensors level. Same engine as ship upgrades (`stats0` reads `S.pup` while `TERRA_STATS`): +2 capacity per rank, +1 charge per match at ranks 2 and 4; Pressure = max Gravity, Water = earlier hazard warning, Temperature = slower Oxygen drain, Oxygen = tank and Oxygen per tile.
- The Shipyard (S.up) and ship subsystems no longer affect planet runs.
- Planet subsystems (`PRELICS`, 3 slots, `S.prel`): Gravity bulwark, Aerators, Buffer banks, Scrubbers, Ablative shield, Cryo vents, Radiation baffles, Spillways, Seed beacon, Data uplink, Colony kit. Offered 3-of on Survey wins, 2-of on Terraform wins and by the Seed vault anomaly; picked in an offer screen (reopen from the Sensors room).
- New anomalies: Survey archive, Drifting probe, Seed vault. Beacon, Flux, Rift and Signal options now also pay Data.
- Old reel calibrations (`S.station.cal`) are no longer spent or shown; the three old-reel relics are retired from the offer pool.

## Known leftovers / candidates for removal (not yet done)
- Old reels engine: `openTerra`, `tfPlan`, `TF`, `tfMod*`, Test Terraform debug row, `tfLog`, Terra-reel calibrations (`S.station.cal`) -> convert to Sensors upgrades bought with Data.
- Relics tied to old reels: `ballast`, `seismic`, `dampener` (orphaned once the old screen goes).
- Terraform tokens (`S.bag`, `bagNow`) are dead code.
- Survey veil code (`surveyVeil` now always false; `UNSURVEYED` strings remain unreachable).
- Old Survey depth features (storm env, flares-required, fast flight) now only matter for the Exodus run; `FORCED[2]`, `DEPTH_UNL`, `depthOutline` still describe depth 2 partly.
- Briefing for planet runs still shows the ship tile-loadout row (flare tile etc.).
- Legacy "Tach drive / galaxy" jump path (`openTach`, research) still exists for non-constellation saves.
- Pre-existing: 2 of 6 built-in smoke tests fail on main too (research, captain tips) because they assume non-constellation mode.

## Planned
1. Data -> Sensors upgrade rows (Terra-reel calibrations become planet-run upgrades).
2. Attack runs gain crew; repeat Attack raises system threat.
3. Chain combos/Overdrive tagged Terraform / Runs / Both.
4. Longer win/fail cinematic in the planet viewport.
5. Exodus run keeps storm + gap; remove them from Survey code paths entirely.

## v141
- Restored green (#38e09b) everywhere the Oxygen grey swap had spilled (Sensors colour etc.); grey stays only for planet-run Oxygen.
- Terraform runs no longer load Afterburner or Credits/Crates tiles (load = line, nova). Survey loads line, nova, loot (Data).
- Removed the old Terraform token bag (G.bag accumulation and debrief row). `bagNow/bagTotal` and `.tf-bag` CSS remain as dead code for the reels cleanup.
- Terraform/Survey now end in the standard debrief screen (`d.terra`, `d.noPay`) with a planet instead of the ship; skin is restored in goMap/goStation.
- Terraform finale: win 4.8 s (planet morphs barren to lush, shock rings, sparks, flash, caption pops), loss 3.4 s (fracture flash, debris, collapse).

## v142
- Terraform now needs a win of each run type (Trade, Attack, Survey) at that system: st.rt[0..2], shown as 'next: <run>' on the card.
- New training lesson 'Run types and planet boards' compares Trade/Attack/Survey/Terraform tile systems; stale tips (research, Survey flares) updated; first-time tips for planet runs.

## v143
- Launch cinematics (launchCine): Trade zoom-in, Attack orbit with chaser and bolts, Survey hover and scan, Terraform planet focus with reels and frame. Tap to skip; skipped under reduced motion; failsafe resolves it.
- Map: extra pan room equal to the star details panel height (chartOcc) and auto-pan so the selected star clears the panel.

## v145
- Terraform gate revised: a new game needs a win of each run type once (S.rtG, global, order shown as 'next: <run>'). After that (S.tfU set on the first Terraform win) one cleared run at a system is enough. Tester feedback may relax this to always-open.

## v146
- Room submenu button (#rcOpenBox) now sits above the room card, below the room tabs. Sensors room text updated for Data planet upgrades.

## v147
- Nav labels use the player's ship name (shipTag(n) truncates with an ellipsis: map button 9, debrief 8, hangar tab 7; ship screen title and flight report use the full name). Falls back to 'Ship'.

## v148 — Splash planet, rename to Exodus Run
- Splash: terraform planet at mid-left runs a 30s loop (terraform → lush → destruction → gone/debris → reform), reusing terraPlanetPaint (saves/restores _tpImg).
- Removed splash eyebrow ("Ship log") and tagline. Title now "Exodus Run" (GAME_NAME; head title, apple title, manifest, install text).
- SW cache prefix stays tach9-vNNN; save keys unchanged. Logo/icons still old.

## v149 — Sequence fix, Pilot Tips
- Survey Run now unlocks after 2 cleared runs (DEPTH_UNL [0,1,2], was 3), so new game order is Trade > Attack > Survey > Terraform; free choice afterwards. Map "Depth" tip explains it.
- "Tutorial" at new campaign / Options renamed Pilot Tips (Training remains the scripted, can't-lose mode).

## v150 — Survey win counts as a clear
- Bug: a won Survey Run never incremented st.clears, so Terraform stayed "fly a run here first". Survey wins now add a clear, and stCleared(st) also accepts any recorded run type (st.rt) so existing saves heal.

## v151 — Terraform polish
- scopeLine(): viewport/banner text per run type (Survey/Terraform/pursuit/storm/all clear) instead of always "<pursuer> ON SCOPE".
- Terraform launch asks for a do-or-die confirmation; Credits counter hidden in Terraform runs (shown as Data in Survey).
- Failed Terraform = Destroyed system: debris mark on map and card, Launch/Terraform disabled, toast on attempt. Terraformed worlds radiate green on the map.

## v152 — Exodus Gate cinematics
- launchCine modes 'gate' (ship approaches the opening Exodus Gate, deep thoom, shake, flash) and 'arrive' (gate flash, hyperspace streaks settle into a star field, ship emerges).
- Exodus Run launch uses 'gate'. Jump On plays 'gate' then, after the new constellation is generated, 'arrive' before the map reveals. Reduced-motion skips both.
- Noted for later: no Gate keys in the game.

## v153 — Exodus Run staging
- Pulsar: body.exo brightness pulse on board+viewport, period 4.2s→1.25s as the gate nears; each beat plays a thoom whose pitch, length and volume rise with progress (plus screen shake late).
- Viewport: much larger Exodus Gate (grows and slides toward the ship, rotating rings, inflow sparks) and animated drifting debris (34 chunks, faster/larger near the gate). Normal jump-gate drawing skipped for gate runs.
- Pilot speech at 3/14/50/78/92% progress, on top of the existing stage barks.

## v154 — Constellation picker, earlier pulsar, smaller speech
- Pulsar/thoom progress curve eased (pow .55) so the pulse is clearly felt from roughly a third of the run; min intensity raised.
- Speech bubbles (huge) ~25% smaller.
- Jump On: gate approach > "Choose your next constellation" frame (3 unvisited constellations with mini star maps; Crux stays the first) > arrival cinematic > map. S.consDone tracks visited constellations; genGalaxy takes an optional constellation index.
- Fix: launchCine's delayed hide timer from the gate cine hid the arrival cine, flashing the debrief behind. Timer is now cleared on the next cine.

## v155 — Constellation fix, drone sounds, wallet layout
- Bug: ensureGalaxy() regenerated a fresh galaxy (no `td` yet) with the default constellation, ignoring the picker. g.ci now stores the constellation index and ensureGalaxy passes it.
- sfx.droneBuzz/droneFix: mechanical buzz for drone repairs, hull patch and payload clears (fireDrone).
- Wallet: 3 rows x 2 with separators: Credits Alloy | Data Staff | Legend Rating. Data always shown, Staff (S.station.pop) added. Tooltip is bulleted.
- Overdrive cinematic audit: dedicated after-cine only for Afterburn (afterburn) and Repair (mend); Counterfire, Power slots, Tanks share the generic boardclear; Rail loader has none.

## v156 — Overdrive cinematics
- closeBurst maps fin.n -> cine: AFTERBURN afterburn, HULL RESTORED mend, PURSUER DRIVEN BACK counterfire (3 volleys of the Exodus return-fire bolts, red tint, pilot call), TANKS TOPPED fuel (mend drones recoloured gold + fuelFill/pour sfx), POWER SLOTS slots (pips streak from the board to the systems that earned them via streak()/gaugeTarget). Rail loader unchanged.

## v157 — Refinery Tile Boost (first pass, balance guesses)
- Launch preview: "Tile boost" bar above Tile systems (not on Terraform/Exodus briefs). Needs a Refinery; cap by Refinery level [0,2,4,6]; each pip melts boostCost() = 45 Credits (+12%/constellation). +/- buy and refund until launch. Stored in S.boost; consumed at launch into G.boost (not in training or Terraform).
- randType: special tile weights (Credits, crates/Data, burner/flare = w[5..7]) multiplied by SPECIAL_CUT .95 * (1 + .15 * boost) outside Terraform/training. The 5% base cut applies always.
- Refinery room shows a Tile Boost info card. Lasts one launch (user did not choose a duration; default).

## v158 — Themed run music, Boost stock with cog icons
- New generative tracks (original, no borrowed melodies): 'exodus' (84 bpm G-minor brass march, timpani, snare, Atari-style square pulse that quickens with threat, tritone stab) used for Exodus Gate runs; 'terra' (108 bpm D-major, rising fourths/fifths melody, harp arp, strings, fanfare swell) used for Terraform runs (not Survey, not training). trackStep(k) replaces the STEP_RUN checks.
- Tile Boost reworked: Credits are melted into Boosts at the Refinery (S.boosts stock, cap by Refinery level, 45 CR each). The Launch preview's Tile systems panel has a -/+ to assign Boosts (S.boostUse) with cog icons; they are consumed at launch. Old S.boost values migrate into the stock.

## v159 (Starless patch)
- **Economy:** one rule for perpetual upgrades. Ship systems cost `120 × 1.35^level`, ×(1 + 10% per constellation) (`upCost`); past level 4 each Overclock is +1 flat capacity. Planet upgrades (Data) keep 12/28/48/75 for ranks 1–4, then `75 × 1.35^(rank−3)` with no cap (`puCost`). Chain Drive also scales by constellation. Threat is +2 per constellation through the ninth, then +1 (`thrBase`). Model in the session sim: with tester-level income the base tier (L4 everywhere) lands around constellation 3–4; average system level about 7–8 at constellation 9 and still rising slowly after.
- **Ophiuchus:** hidden 10th constellation (`hidden:true`, `FINALE_CI`), offered alone once the nine are done; afterwards the nine cycle endlessly. Default constellation index uses `MAIN_CONS`.
- **Starline:** a ×7 chain (×6 stays the player's slot-4 perk choice) freezes the run and the board becomes a night sky. Drag one unbroken line through neighbouring tiles (diagonals allowed, no revisits, no crossing, step back to undo). Closing on the first star clears everything inside. Length cap `16 + 2 × Codex` (a closed 5×5 ring ≈ 25 tiles, matching the best ×6 slot perk, Strafing run ≈ 23). Tiles go through `clearCells`, so they charge gauges. Timer 6 s + 0.1 s per star of cap. State `SL`.
- **Gate Trace + Codex:** reaching the Exodus Gate opens `gateTrace` (trace the constellation's edges star to star while the Warden drifts in; 12 s + Lore + encounter bonus). Pays 40×C×accuracy CR and Legend, then the Exodus cinematic. `S.codex[name]={best,times}`; Codex and pilot traits shown under the hangar record.
- **The Warden:** `WardenSprite` (48×72 procedural pixel sprite) embedded. New game opens with her scene (`wardenOpening`), and each constellation's Exodus Gate launch plays her scene with two of three choices (`WARDEN_GATE`, `GATE_CH`).
- **Traits + encounters:** Nerve, Rapport, Lore (`S.attr`, max 10). Encounters at Arrival (new constellation) and Midpoint (first terraform) from `ENCOUNTERS`; choices check a trait, pay existing currencies (scaled 25% per constellation), and raise that trait by 1. Next-run modifiers in `S.nextMod` (gap, trace, charge). Legend milestones (`LEGEND_STEPS`) grant a free trait point, picked when the map opens (`storyTick`).
- **Anomalies:** eight run-type anomalies (`rt`: trade, attack, survey, terra) with a 30% chance after a cleared run; map-arrival anomalies use only untagged ones.

## v160 (story expansion)
- **Encounters:** 24 total (`ENCOUNTERS`). New ones lean on Rapport. Choices can set `flag`s (`S.flags`); callback encounters (`need`) only appear once their flag is set, and get a 60% priority when eligible (pilgrims, hermit, refugees, map-drone).
- **Ship log:** an arrival line per system type on first visit (`ARRIVE_LOG`, toast), and a debrief "Ship log" line for a terraformed world (`EXIT_WIN`) or a lost one (`EXIT_LOSE`). `S.seeded` / `S.lost` count worlds across the campaign.
- **Warden reacts:** `wardenReact` inserts one line into her gate scene: a world you lost in this constellation, else the next unseen Lore reveal (every 3 Lore, `WARDEN_LORE`, `S.wardenLore`), else a Legend rumour (Legend 200+).
- **Ending:** finishing Ophiuchus plays `playEnding` (Warden's last lines, then an epilogue tally) before the next constellation pick; `S.endingSeen`.
- **Story tests:** Options > Story tests. Plays the opening, ending, any gate scene (with or without a reaction line), any encounter, ship-log lines, Gate Trace and the Legend pick in sandbox (`STORY_SANDBOX`: nothing paid, saved or marked seen). Run-type anomalies use the real panel. Starline fires from it during a run. Trait presets 0/3/6/10 do save.
- **v160.2 Story tests > Cinematics:** full-screen launch cinematics (`CINE_LAUNCH`: each run type, Exodus Gate jump, new-constellation arrival) play anywhere, one at a time or all in a row. In-run cinematics (`cineRun()`: pursuer attack in/repelled/lands, the five Overdrive finishes, board clear, every chain perk, Starline, Exodus escape) play from the pause menu during a run, individually or chained; they are visual only (no perk `apply`, no damage).
- **v160.3 Debug menu:** every test tool now lives in one tabbed Debug menu (`openDebug`), opened from Pause > Debug in a run or Settings > Debug from the map. Tabs: Tools (economy +CR/Alloy/Data, difficulty, Overdrive mini-game tests, Terraform Run and old-reels tests, Gate Trace, Starline, Legend pick, trait presets), Story (sandboxed scenes), Cinematics. The old debug rows in Settings are gone.
- **v160.4 Starline intro:** a 1.2 s opening (`STARLINE_INTRO`) before drawing: white flash, slow-motion burst of ~70 stars and two rings from the board centre, a STARLINE title, and a layered slow "boooom" (`starlineBoom`: falling sub-bass, air swell, high shimmer). Input and the timer start after it. Each touched tile flashes, ripples a ring with four rays and pops its star; the first star is gold.
- **v160.5:** `diffMul()` (+7% per star tier, +10% per constellation) now drives every non-tile bonus. Chain combos: Afterburner, System surge, Patch & refuel, Decoy flare scale (with Chain Drive too); Damage control, Target lock, Chain echo, Strafing run and Bombing run (renamed from Mega clear) stay fixed, and the Combos tab labels each. Overdrive: Afterburn (AU, gap), Counterfire (gap), Fuel snake, Repair and Power slots scale; Rail loader (tile rounds) stays fixed; the Core panel shows the current multiplier. Drone bay shows a per-level table (drop rate, lines, bomb size, seeker repairs, hull seal); payloads are tile effects, fixed by level. Pilot traits moved to the top of the Quarters tab as three side-by-side chips. Scaled decimal values (AU) keep one decimal.
- **v160.6 Story scenes:** every encounter shows an animated pixel vignette (`drawVignette`, 160×100 scaled up, kinds ships / station / beacon / wreck / world / moon / sky, mapped in `VIS_OF`); the epilogue draws a constellation. The pilot's portrait sits at the top-left of the dialogue box. Only the Warden's spoken lines get wrapped quotes, and never a line that already starts with its own quote (fixes ""double"" quotes); narration lines are unquoted.

## v161 (Phase 1: show, don't tell)
- **Map lanes:** once the current star has been run (`laneOpen`: cleared, terraformed or gate won), its lanes animate outward with a travelling light and the move cost on a pill at each midpoint (red when short). First time: lanes pulse and the pilot says so (`laneIntro`, `S.flags.lanes`).
- **Match hints:** `drawHints` overlay links the nearest identified contact that still needs charge to its gauge (dashed line, gauge glow `.gauge.need`) and outlines that colour's tiles. On for the first 3 runs (`S.hintRuns`, `HINT_RUNS`), then only after 5 s without a move; Settings > Match hints: Auto / On / Off (`AUD.hints`). Badge position is scaled by the viewport's CSS size.
- **Debug > Tools > Onboarding:** "Replay first-run help" resets the hints and the lane intro.
- **Text inventory:** every player-facing string of 12+ words was exported to a review workbook (316 strings, ~7,300 words) for keep/cut/rewrite decisions in Phase 3.
- **v162 Scanner briefing (prototype):** Debug > Tools > Briefing style: Classic / Scanner (`AUD.briefStyle`), plus "Preview this star". Scanner replaces the briefing's top half (portrait, readouts, Expect list, bonus/twist list, Exodus paragraph) with one radar canvas (`scanApply`, `drawScan`): a sweep locks Threat / Distance / Gate pay (Data for Survey, Settlers for Terraform) / Pursuer (Gauges for Terraform) in turn, the top three contacts appear as blips with the system icon that answers them and a 3-step frequency bar, unsurveyed systems show amber "?" blips, Exodus runs get a Quiet / Pursuer / Flares bar, and bonus/twist become two chips cut to 6 words (tap for the full line). Run type and loadout rows are unchanged. Classic stays the default.
- **v162.1 hotfix:** the scanner briefing's draw function was named `drawScan`, the same as the star card's system panel, so it silently replaced it and the expanded panel drew nothing. Renamed to `drawBriefScan`. Before each release, check for duplicate top-level function names: the script is one scope, so a duplicate overrides with no error.
- **v163:** Scanner is the default briefing (`AUD.briefStyle` unset = scanner; Debug > Tools keeps "Classic (old)"). The star card no longer expands: the Details/Less button and its system panel (`#swScan`, `drawWidgetScan`) are gone from the card, leaving header, stats, alloy buy and run-type buttons; the scanner briefing shows the details at launch. The old panel code is left in place, unused.

## v164 — First-hour fixes (Phase 3 text + upgrade discoverability)
- Tester report (iPhone, 40 min): won 3 runs at A/S, reached the Exodus Gate with **zero ship upgrades** and 473 credits banked, lost in 85 s. Nobody found the upgrade loop.
- **Shipyard now sits in the top-middle bay** of the ship diagram (swapped with Sensors) and is first in the room chips and the default selection.
- **`upgradeReady()`** is the single source for "what can this player afford now" (ship systems under the Shipyard cap + affordable room builds). Everything below reads it, and any future upgrade navigation should too.
  - Gold count badge on the map's Ship button and the debrief Ship button.
  - Rooms with something affordable get a pulsing gold outline and an **UPGRADE ›** tab; their chip shows a count; the Shipyard's open button shows "N ready".
  - Affordable buy buttons in the hangar pulse.
  - New captain tip `upgrade` fires on the map after the first win if nothing has been upgraded.
  - Briefing warning **SHIP UNDER-BUILT** when system levels (sum of weapons/shields/sensors/engines) < threat−3 (gates: threat−2). Tapping it goes straight to the Shipyard.
- **Phase 3 text:** every captain tip rewritten to one or two short sentences; four tips now carry a looping mini-demo (swap, Starline loop, contact, upgrade). Room descriptions, run-type notes, first objective and several briefing info tips cut to one line each. Copy describes what things *do*, not where menus are, so it survives a navigation redesign.
- **iOS audio:** resume whenever the context is not running (iOS reports `interrupted`), on any tap, with rejections caught. Fixes "Failed to start the audio device" and silent sessions after app switching.
- Navigation proposal (not built): "the room is the menu" — tapping a room opens a sheet with that room's real contents (Shipyard = the four system rows), with the room's own level-up as one row on top. Removes the room card + hangar hop.

## v165 — Visual constellation readout + "the room is the menu"
- **Constellation readout** (first time at each constellation) is now visual: an animated route from your star to the Exodus Gate with the ship flying it and the terraform seal slots, plus numbered steps each with a looping mini-demo (match 3 → reach the jump point → terraform N worlds; later constellations: terraform + upgrade first). One line of pilot text.
- **Upgrade navigation, one layer removed.** Selecting a room on the Ship screen shows that room's real panel inline (Shipyard = ship system rows with buy buttons, War room = combo loadout, Habitat = crew deck, Sensors, Refinery, Drones, Core). The room's own level-up card sits below it, reachable via "Room level ↓". Upgrading weapons is now Ship → Yard (default) → buy.
  - Implementation: hangar `.hpane` nodes are moved into `#roomPane` (`stationPane`) and moved back (`panesHome`) when the hangar opens. `renderHangar` re-renders the Ship screen when called from there (guarded by `RS_BUSY`).
  - `openRoom()` from the map (e.g. Sensors button) now lands on the Ship screen with that room selected. The hangar screen remains for Captain's quarters.
  - Training "Ship upgrades" lesson updated (tap Yard instead of Open → hangar).
- Crew deck note trimmed to one line.
- **v165.1:** combo slot picking restored on the Ship screen (the hangar chose slots by tapping its bay art, which the inline panel doesn't have; the existing hidden `#slots` buttons are shown inside the War room panel, 4 across). Swap demo's charge gauge is now horizontal, like the real system bars.
- Hangar screen, `drawBay` art (ship bay preview, combo slot art, room bay labels) and the room-card Open button code are untouched and still reachable via `goHangar()`; only room navigation stopped routing there.

## v166 — 3D ship view (prototype, tester branch)
- The Ship screen shows the ship as a slowly turning voxel model built from the same pixel sprite (`makeShip`), so paint and upgrade parts carry over. Drawn on the 2D canvas into a low-res buffer (no 3D library). Drag to turn and tilt; it idles, and snaps to face a module when one is picked.
- **Every room is a module on the hull:** Shipyard = twin engine nacelles with live exhaust; Overdrive core = reflector dish with a glowing focus; Habitat = raised deck with lit windows (rows grow with level); War room = bridge tower with red lights; Sensors = mast with crossbar array and green beacon; Refinery = smelter pod on the port wing; Drone bay = hangar pod with orbiting drones (one per level); Cargo = container stacks. Unbuilt rooms are faint ghosts ("+" label); anything affordable glows gold.
- Tapping a module (or a room chip) slides up a panel: header with ‹ module › and ✕, the room's old bay art on top (ship bay, combo slot art, forge, scopes, crew deck), then the room's controls and its level card. Swipe the panel sideways or use the arrows to step through modules; the ship turns to each.
- Debug → Tools → SHIP VIEW switches between the 3D ship and the old cutaway (`AUD.shipView='classic'`). Training lessons always use the cutaway.
- Known rough edges: labels can still crowd at some angles; voxel shading is simple; the module art is first-pass.

## v167 — 3D ship: smoother, shaded, still the same ship
- The voxel model is now built from the sprite **upscaled 2x with EPX corner smoothing** (stair-steps become diagonals; every 2D pixel still maps to a 2x2 patch of the same colour).
- **Rounded hull:** thickness follows a chamfer distance to the sprite's edge (`h = min(cap(|y|), 1.25·√d)`), so the spine swells, wings thin out and the nose tapers. Only visible surface voxels are kept.
- **Lighting:** per-voxel normals from the surrounding empty space, smoothed over neighbours of the same part; Lambert light from the upper left plus a small specular highlight; emissive parts (exhaust, dish focus, windows, beacons) ignore lighting. Palettes are precomputed per colour so per-frame cost stays low.
- Modules rebuilt from smooth primitives at the finer grid (tubes for nacelles and pods, a parabolic reflector dish, a windowed habitat deck); the mast and tower now sit on the hull.
- Rendered at half resolution (was third) for finer pixels; the ship shrinks a little while the panel is open so it stays fully in view.
- **v167.1:** combo perks are locked until 4 cleared runs (`UNL.perks`), but nothing said so. Now: the War room shows a "COMBO PERKS LOCKED · 0/4" banner with a progress bar (slots and perk list dimmed), the combo loadout art carries a LOCKED strip, and in a run the first ×4+ chain while locked pops "COMBO PERKS UNLOCK AT 4 WINS · n/4". Once unlocked, a ×4+ chain that lands during the perk cooldown pops "PERK RECHARGING" (at most every 3 s).
