--[[ MoveLogger v3.47 — move recorder for battlegrounds games. F6 start/stop, F7 arm, F8 hide, F9 hit phase. ]] local __ML_MAIN = function()
-- 3.47: Trench - one gun or enemy that can't be written no longer stops its whole file (in your 3.46 run _guns and
-- _enemies stopped updating after 44s): each is written on its own, a failure leaves a "-- … failed: why" line in its place.
-- 3.46: Trench - its enemies lose their Humanoid once the game turns them into its own bodies (TD2_Body / TD2_HP): they are
-- now found by the game's own attributes and tags (and in its Enemies / NPCs folders, checked every 2s), their health read
-- from TD2_HP, their animations from any Animator; the advanced session starts with the session (it waited ~27s behind the
-- data dump, missing the first fight); the armour lookup can't hold an enemy up any more.
-- 3.45: Trench fixes - its enemies start as "DeadBody" corpses and get up as ShamblerStill / PursuerStill...: the kind is
-- read again when a model is renamed or its attributes change (and TD1_Bal names the exact variant), so the fight lands
-- under the right enemy; damage is also read from Trench's own TD2_HP attribute; every Animator in an enemy is watched
-- (also ones added later, and what was already playing); your first-person arms are no longer counted as enemies; the
-- gun you hold is read from your character when the equip wasn't seen (no more "?" shots); melee hits name their target.
-- 3.44: a Trench adapter and its own advanced session (Record tab → Session while in Trench). Found on joining (it keeps
-- looking for 2 minutes). Its gun kit's BridgeNet packets (one remote, SPH_BridgeNetEvent) are named from AutoSerde, and
-- four more files: MoveLogger_trench_guns (every gun / melee / grenade's WeaponStats written out, values, ammo, its packets
-- named, every shot by gun and shooter - yours, players', enemies' from the server's tracers - with the real fire rate,
-- your hits / damage / kills, your viewmodel 20/s), _enemies (every enemy kind: armour from the game's EnemyArmorConfig,
-- attributes, its npcConfig written out, weapons, animations, speeds, lives, killers, its fire rate, its attacks on you
-- with the wind-up, a model builder), _combat (melee, dodges, heals, abilities, grenades, explosions, hurts, your state,
-- every remote and packet counted) and _mission (objectives, waves, captures, votes, system messages, the map, your path).
-- 3.43: an Examination adapter and its own advanced session on top of the session (Record tab → Session while in
-- Examination). Found on joining (it keeps looking for 2 minutes while the game loads). Its Network module's nameless
-- remotes are named (the same library as CombatW's), and four more files: MoveLogger_exam_guns (each gun's settings from
-- its runtime Client module, attributes, values, its __listener traffic both ways, every tracer the server sent by gun and
-- shooter with the real fire rate, magazine drops, your viewmodel as a builder and 20/s from the camera - sway, recoil,
-- ADS - and the damage your shots did), _enemies (every infected / soldier / boss kind: health, speed, values, every
-- animation it played, speeds, lives, what killed it, its attacks on you with the real wind-up from its animation's start
-- to your health dropping, a builder of its model), _combat (parry / bash / executions / neck snaps / QTE / stagger /
-- flashbangs / C4 / landmines / heals / infection both ways, every hit you took and by what, your state folders and
-- animations) and _mission (GameFlags, objectives and waypoints, attributes, theme / alarm sounds, mission remotes,
-- your path, every class's loadout).
-- 3.42: a real Dueling adapter - found when you join even if the game is still loading (it keeps looking for 2 minutes),
-- with a toast; and its own advanced session on top of the fighting-game one (Record tab → Session while in Dueling): the
-- game's own ActionManager hooked (every action you run, every call on it timed, impacts with the game's Parry / Block /
-- Dodge / Hit resolution, staggers, mini-stuns, your parry / block / dodge windows), every fighter's actions from the
-- server, Health / Posture / Ult energy changes with who hit, all combat / match remotes named, how the character system
-- is wired, every fighter's model per weapon. Extra files MoveLogger_dueling_actions / _combat / _match / _models.txt.
-- 3.41: fighting-game sessions - Dueling and CombatW adapters (any other game: the generic one), Record tab → Session:
-- every action by you and everyone near (animation, length, speed, markers, what you pressed / sent before it, the hits
-- it landed and when, blocks / parries / guard breaks / staggers against it, the gap to your next action = the real
-- swing delay), per-animation averages, parries / clashes / criticals / ultimates / finishers by name, every fighter's
-- attributes / values / health / states / animations, every remote by name (CombatW's nameless ones named from its
-- Network module), the game's own data modules (weapons, attack timings, hitboxes, criticals, ultimates, shake presets)
-- written out in full, camera shakes (the game's shake module's calls with their numbers, and jitter), cutscenes (the
-- Scriptable camera's whole path at 60/s), lighting / post effects, effects as builders, sounds, and the UI recorder.
-- UI: each popup now also has its pixel Layout (every visible piece's box, the screen size) - placements can be matched
-- exactly; sessions raise the UI change caps. Builders: a reference to one of several same-named siblings now says
-- which one ("MeshPart#~2") - the Powder Sabre's blade weld pointed at its hilt because both were "MeshPart".
-- 3.40: Powder session fixes and additions (from comparing the rebuilt test with the real game on video): zombie looks
-- are taken once each body is built (3.39's came out empty - queued too late); _view gains HudByTool (per thing you hold:
-- the phone action buttons Powder puts up with their icons and pixel boxes, the fire button's picture, which in-game
-- panels show, the hotbar / health bar boxes, which of your parts are drawn in first person) and MyCharacter (the class
-- uniform's Shirt / Pants templates, body colours, accessories, your body's tree).
-- 3.39: Powder session: every zombie look (up to 8 per kind - outfits, clothes, hats - each taken once fully built, so the
-- Barrel's keg / torch / coat are in it; 3.38 took one per kind 0.3s in and the Barrel's came out empty) and the client's own
-- zombie templates (ReplicatedFirst.ZombieReplication: every kind's body, props, outfits) in _world; and what zombies do on the
-- sappers' buildings: 5/s every zombie on each barricade / spike box - when it got on, its states and speed there, the damage
-- it took there and whether a player's hit explains it, whether it died there, when it got off - and zombies changing state
-- beside one (blocked, climbing, attacking it).
-- 3.38: Powder session, much deeper (from how Powder's own client works). Five more files: _view (first person: how the game
-- drives your arms / weapon from the camera - shoulder and HandleWeld C0s, the torso's LocalTransparencyModifier, ADS FOV,
-- zoom, mouse lock, sensitivity - 20 a second; every press / release / touch with the button under it, what you held and what
-- was playing, and what followed within 1.2s; "flows": per weapon, what each press did - e.g. the first click aims, the next
-- fires), _fx (every :Emit with the emitter as a builder, every effect that appears in the world, world tweens, every sound
-- played, lighting / post-effect changes), _build (the sappers' blueprints, every building placed: who, where, its health /
-- progress over time with the zombies at it, when it went), _grabs (the GrabRemote on your character and every grab / pin /
-- struggle: 10/s where the zombie holds you, your body, the camera, both sides' animations; every zombie grab-type state on
-- anyone), _others (other players' aim / reload poses from their joints, their ammo, their weapons' third-person sounds; the
-- game's own animation Play/Stop calls with fades, its raycasts / overlap checks by script, its PivotTo on characters).
-- 3.37: Powder (Napoleonic zombie survival). Adapter: its server effects (Remotes.Tracers / EmitParticles / Gib...) as
-- named EFFECT calls, CameraShake as CAMERA, PlayerDied / PlayGrabAnim as HIT, everything you send (every remote and every
-- tool's own: Fire / Reload / Swing / HitZombieZM...). Powder session (Record tab → "Session", or Settings → "Powder: session
-- on join"): rounds (every GameStates value, spawns per round, alive counts), the zombies (per kind: health, speed in each
-- state, state times and what follows, each action's range / wind-up / damage, deaths and what killed them, their drawn
-- model as a builder and the animation for each state, every zombie's timeline), every player (class, tools, draws,
-- animations named, shots from the tracers, gore, health, deaths, positions, scores), your weapons (Configuration, grip,
-- ammo over time, all their traffic, animations with markers, shots' spread, camera / weapon / FOV while armed), the world
-- (GameStates, every Configuration and data module, zombie assets, your folders, the map), every event in order, and the
-- UI recorder with the HUD as builders. Six files, MoveLogger_powder*.txt, every 60s and when it stops.
-- 3.36: two new adapters. AUT (A Universal Time): the server's effects (Remotes.Output "FX" → EffectsHandler.CallEffect,
-- named - "VergilVFX/Slash" with its arguments) and the ones the game runs here itself (CallEffect wrapped), its
-- BridgeNet2 bridges read with its own library (Knockback / StepVelocity / Ragdolled / Stunned / CallReplication /
-- MoveInput / HitSounds / HitAnimations... - every bridge the server made), its ByteNet packets read the same way
-- (Cooldown / Projectile / Input), your move presses (MoveInputController.FireInput: the key and the move it resolved);
-- Auto tab: your current stand's moves pressed one by one (it can't switch stands - that's items in AUT).
-- DCYF: its Warp networking read (one buffer remote for everything - each message named by its own identifier table:
-- Replicate = the effect modules (ReplicatedFirst.Replication: "Gojo" counter with attacker / victim, WallCombos,
-- Skills...), SoundReplicator (each sound's id / volume / which animation it's synced to), Cutscene (the camera rig),
-- Ragdoll, Hitbox, StartCounter); Auto tab: equips each counter (Events.SetCounter) and swings, for you to get hit into.
-- 3.35: Kage. Its own adapter (it was read as Chaos - same Packet framework, different game): every packet it sends
-- you, read with its own Packet library and named - effects (Effect.new: "Kakashi/White Blade/Activate" with its data;
-- the character ids in it - ownerId / characterId / victimId... - turned into the characters, so who did it and who it
-- hit are known), your own moves' effects (Effect.Send, run here first), every velocity its Velocity module applies
-- (ApplyImpulse / SmoothForce / AlignPosition / BodyForce... with all their settings - the server's knockbacks AND the
-- ones its effects run here), movers (createMover / setMoverDirection / setMoverProperty / tweenMoverProperty), grabs and
-- swirls (who, whom, on which part, the offset), its character packets (teleport, anchored, walk speed, animations by
-- name with speed / fade / weight / time), air combos, ragdolls, health, cooldowns (how long each move's is), states,
-- attributes, camera shakes, cinematics, rocks, destruction, sharingan reads; what you send it (moveInput with the move's
-- name - an armed recording starts on your press), its private-server panel for the Auto tab (switch moveset,
-- Ability / Dash Cooldown 0, Usable Without Charge, Add Charge, Spawn Dummy). Unloading now also undoes every adapter's
-- wrappers (Strike / JSDD / Kage - only Myo's was undone before).
-- 3.34: a pass over every adapter for Precise. Every game: Commands (each movement command the server / game sent -
-- Velocity settings, knockbacks, BodyMover, ApplyVelocity, createMover, grabs... - with what it actually did to that
-- body: its speed before, the peak after and when, in its own facing, how far it went by 0.25 / 0.5 / 1s, the mover it
-- made), Grab offsets (each victim from your root every frame: R / RY), Pivots (the game's own PivotTo /
-- SetPrimaryPartCFrame on characters and effects - targets from your root), Sent (everything you send the server -
-- your inputs' exact times), CameraOffset; all of them on the AnimClock. Strike: its BodyMover remote (Type /
-- Properties: Velocity, RelativeVelocity, Duration, LerpDuration, ScaleRange...) and the movers its own scripts make
-- are logged as movement now. Chaos: its character packets name characters by number - now resolved to them, and
-- teleport / anchored / platform stand / auto rotate / walk speed / jump / collision / animation packets classified.
-- RED / JSDD movement sent with no character in it is yours.
-- 3.33: more precise everywhere. Every game (not just Myo) gets the Precise section, now with: the game's own hitbox
-- and ray queries (GetPartBoundsInBox / InRadius / GetPartsInPart / Raycast / Blockcast / Spherecast / Shapecast - where,
-- how big, what they found, which script), its animation calls (Play fade / weight / speed, Stop fade, AdjustSpeed,
-- AdjustWeight), ApplyImpulse calls and velocity kicks (a body's speed changing in one frame), the camera every frame
-- (from your root and from the start, FOV), humanoid changes (WalkSpeed / JumpPower / HipHeight / Sit...) for you and
-- victims. Builders now keep each part's position (CFrame from the root - effects with loose parts came out stacked),
-- each mesh's real size (MeshSize / InitialSize - meshes came out the wrong size when rebuilt), clothes / body colours /
-- character meshes, humanoids, sound effects (reverb / EQ / pitch...), constraints, prompts, billboard offsets.
-- Animations whose length read 0 (not loaded yet) are read again. Nightbound: a 4th file, _world.txt - its databases
-- (ItemDatabase, CosmeticDatabase, every data module, in full), every proximity prompt (lockpicks, chests, stashes,
-- shops: shown / held / triggered, the object's model), every object the server or you sent (loot containers and
-- what's in them), what the server answered each ask (Buy / Sell / Refill / Equip...), your inventory (Backpack) and
-- currency over time, every input you made (keys / taps / clicks, where, when - minigame timing), all of its remotes.
-- 3.32: "Invalid value for enum FontWeight": some of Nightbound's UI text has a font weight outside the enum - reading
-- it threw, and every save with UI in it (the deep session's assets / UI files) failed there. Read safely now.
-- 3.31: deep session fixes from your first one: its saves after the first stopped coming (each save now says how it
-- went - Saves in the file, a toast and _assets_error.txt if one fails; one at a time; every 60s); the weapon is the
-- one you last equipped (Nightbound's gun sits inside "ViewModel" - it was called that) and what you hold is looked at
-- again after each equip; your MousePosition attribute (and anything that fast) 2 a second, the rest counted; only
-- ReplicatedStorage pieces with effects in them (its map props filled the storage list); each NPC type's own model
-- as a builder (with its weapon).
-- 3.30: Nightbound deep session (runs with the session): every gun / melee asset in its storage and every weapon's
-- Settings as builders (meshes, textures, SurfaceAppearances, offsets); your viewmodel and third-person gun each time
-- what you hold changes (which weapon, by name - your hits on NPCs say it now too); every animation on the viewmodel /
-- you with its markers; the viewmodel's sway / recoil from the camera, the camera's shake from your head, FOV; every
-- shot (spread, origin), everything sent / received / bindables in full (damage, hit markers, kills); every bullet's
-- template and flight (speed, drop, lifetime); every new effect (muzzle flashes, shells, impacts, blood) with builders,
-- counts and lifetimes, every :Emit(); Lighting + post effects and every change to them; every sound played; your
-- health / attributes; and the UI recorder all session (the whole HUD as builders, every popup, change and tween).
-- Light on the game: all event-driven, the big snapshots a few ms a frame in the background, every list capped.
-- 3.29: Nightbound session fixes from your first session: an NPC's weapon (its ServerMeleeModel with the Settings) is
-- given to it as it first comes for you - now picked up then (the attack table was empty: every attack went to "other
-- animations" and no damage was matched to one); your first-person viewmodel isn't taken for an NPC any more - its
-- Settings are listed under YourWeapons (each weapon you hold); NumberRange / Color3 / sequences written properly; its
-- Focus point (where it aims) summarised as distance from you, 2 a second, instead of every change; looped / core
-- animations not repeated in the timelines.
-- 3.28: Nightbound session - log while you play (Record tab → "Session: off/on"; on by itself in Nightbound if Settings
-- → "Nightbound: session on join"). Every NPC near you: its Settings module(s) in full (its whole attack table), its
-- humanoid / attributes / animations / sounds, and what it does - aggro range, chase speed, each attack matched to its
-- Settings (from how far, the real wind-up to your damage, how much, gaps between them), your hits on it, its deaths -
-- per fight (encounters) and summed per NPC type. Saved every 60s to MoveLogger_nightbound.txt, copied when turned off.
-- 3.27: Nightbound (a shooter / survival game, not a battlegrounds: guns, melee, throwables, gear abilities, a
-- first-person viewmodel). Its client combat code hides itself (GunStorage / MeleeStorage Mods.Main are destroyed as
-- they load), so it's read from the network: every remote the server sends (GunStorage / MeleeStorage / Throwables /
-- Events.Player) under its own name - shots / projectiles as named EFFECT calls, hits / damage / downs as HIT,
-- ragdoll / knockback / throws / carries / walk speed / parkour as VELOCITY, camera shakes / flashbangs as CAMERA -
-- and, with hookmetamethod, everything YOU send (your shots' origin / direction, swings, blocks, throws, bashes,
-- gear abilities): who you hit is tracked as the victim. Its bindables (Blood, DamageNumber, CinematicMode,
-- ProjectileHit...), the viewmodel's animations (as RED's), characters in workspace.Chars / NPCs. No Auto tab here.
-- 3.26: Myotherbg precise data (Settings → "Precise (Myo)", on by default there): a Precise section in every recording -
-- every mover on you / them with all its properties, each change, where its target is (from you, from where you
-- started, above your height), how long it lasted and the body's path under it; your root's and every victim's
-- position / velocity / facing / anchored / collision group EVERY frame, their teleports; Anchored and collision group
-- changes; what the server asked your screen (getCameraCFrame: your camera); and the AnimClock - every effect call,
-- damage, mover, state change at its time inside your attack animation (its markers' clock).
-- 3.25: JSDD (Jujutsu Shenanigans-style: ReplicatedStorage.Modules.Player.Replication). Every effect the server sends
-- on Remotes.Replication.Reliable / Unreliable (path, function, ...) and every one the game runs here itself
-- (Replication:FireEffect) logged as named EFFECT calls ("Characters/Gojo/Red.Fire"); its movers (your
-- Remotes.Combat.Velocity settings, ClearVelocity, Pushback, speed changes, Ragdoll) as VELOCITY; its grabs
-- (Remotes.Grab Set / SetOffset / SetBound / Detach) and projectiles as REMOTE; characters in workspace.Models,
-- effects in workspace.Visuals. Auto tab: SwitchCharacter, your attacks as the server gives them (CreateAttack) used
-- through AttackInput, "Ultimate" for the awakening, its commands (Set Cooldowns, Infinite Ultimate, Spawn Dummy).
-- 3.24: Combat tab: "Dash · front · hit" (dash into a dummy - waits for its hit sounds / knockback); every Combat-tab
-- recording tracks the dummy next to you from the start (a dash used to start as a "startup" phase: no victim, no hit
-- sounds, until F9).
-- 3.23: the sounds played on whoever you hit (their hit sounds - on them, not you) are saved too: VictimSounds
-- (they were heard and logged, but never written out - your recordings had no hit sounds).
-- 3.22: two more games. ZBG: its ReplicationRequest effects ({Type = ...}) and its Network channels (VFX = the
-- ClientEffectHandler's Module.Effect(Caster, Data) as named EFFECT calls, Combat / Ragdoll as VELOCITY), the effects it
-- runs here itself; Auto tab: CharacterSelection to switch, your hotbar's tools as the moves, G for the awakening, its
-- PsCommands (NoCooldowns, InfAwe, Awakening one, SpawnDummy). RED (first-person): every packet the server sends
-- (decoded by its own Packet library: PlayVFX / sendVFX / PlaySound as named calls, ApplyVelocity / MovementCommand as
-- VELOCITY, gun fire / hits / parries as HIT), its viewmodel - the arms in the camera - animations logged as yours and
-- marked "viewmodel" (apart from the 3P_ body others see, in a RED section of the summary), SkinVFX's kill / slash
-- effects, characters in workspace.Entities; optionally what you send (Settings: "RED: log your own packets"); Auto tab:
-- melee / gun / movement actions pressed as real input on the keys in Settings → "RED keys", the camera turned onto the
-- dummy, its console's InfBullets / Heal / SpawnEntity.
-- 3.21: Record-tab / F6 / F7 recordings are plain again (no Auto/Combat focus left over: they save to the Moves tab with their own name); the Record tab shows the adapter in use.
-- 3.20: Strike and Chaos. Strike: its effects (Trinity Visuals:DoEffect - your moves' local ones and the server's
-- Visuals remote) logged as named EFFECT calls; Auto tab: SwapCharacters, Skills "UseSkill", Mode "Activate" for the
-- awakening, its private-server commands (No Cooldowns, Infinite Awakening, Spawn Dummy). Chaos: every Packet the server
-- sends is decoded by the game's own Packet and logged by name (newEffect as named EFFECT calls; movers / knockback
-- as VELOCITY; character animations, teleports, cooldowns, shakes...); Auto tab: Reset.Fire(moveset) to switch, its
-- moveset's own move objects for the moves and the awakening, PScommands (DisableAbilCD, InfUltimate, AddUltimate,
-- SpawnDummy). Auto recordings now end 0.9s after the last thing you did (not when the dummy stops moving), and the
-- miss right after a hit doesn't wait for the dummy - much faster.
-- 3.19: an Auto tab (Myotherbg): tick characters, Start - it switches you to each (the game's character menu call),
-- puts a dummy in front of you and uses every move from your hotbar (the game's own "Console Move" call), each its own
-- recording labelled "<character> / <move> · hit" (and "· miss" facing away, if ticked); then the awakening (recorded)
-- and every ultimate move. "Server powers" (your private server): No Cooldown + Infinite Awakening on, dummies spawned,
-- the awakening given / activated for you. Each character is saved to MoveLogger_auto_<character>.txt when it's done.
-- 3.18: HB's camera shakes exactly: every MauioShake the game asks for is logged with its own settings (Length,
-- Intensity, TweenSpeed, AxisMultipliers, FadeStyle, PositionStyle, TSFalloffPercent, EndIntensity) - and the shake
-- offset HB puts on the camera (its MauioShakeOffset) is measured in studs (it moves the camera, it doesn't turn it:
-- the old "degrees" reading made big shakes look tiny / odd). HB's BVPEAK pushes (power, hold, slow-down) are listed
-- under Pushes, with the speed they actually gave you over time.
-- 3.17: Heroes Battlegrounds (HB) - its own moves' local effect calls (shared.RunEffectsMod, the same EffectMods the
-- server's RunEffectMod runs), its EffectsStay / EffectsStayUnreliable / EffectsStayClientBind / LocalEvent /
-- LocalRemoteEvent / UnreliableClientRemote calls (named effects, logged as EFFECT calls with their args in full),
-- workspace.Live as its characters, workspace.Effects as its effects folder. A UI tab: record the UI that pops up -
-- each popup's builder (every Frame / Image / Text / UIGradient / UIStroke / ViewportFrame ... and its properties),
-- everything done to it frame by frame (tweens, sprite-sheet steps, text, gradients spinning), the tweens made on it,
-- UI shown / hidden, ViewportFrames (their camera, the models in them, the animations played in them), sounds and
-- button presses - copied / exported like a move. It can also run alongside every move recording (setting).
-- 3.16: optimized - no fps drops / freezes while logging, same data. The live feed and counters update a few times a second
-- (not on every event); background work queue is O(1) per job; finishing a recording, building / copying / exporting a
-- block and the first arm's sound scan are spread over frames (no freeze at the end of a move); the hitbox / character /
-- dummy scans at the start of a recording run in the background; animations are polled from one loop (not one thread per
-- character) using cached Animators; property lists per class are cached; tween-step changes are batched per frame (no
-- thread per change); names are cached for the hitbox check; the pre-roll buffer and root history are ring buffers; built
-- blocks are cached; the Tween / Emit hook checks the method first. New settings (Settings → Performance): live feed on /
-- off and its rate, per-frame work budget, export budget, animation poll rate, effect-motion / velocity sample rates,
-- change rate, watch limits, max events, tree size, auto-open Moves, hide the window while recording, background scans,
-- a perf readout, and saving settings between runs (executor writefile).
-- 3.15: The Strongest Battlegrounds-style games (Myotherbg: workspace.Live / workspace.Thrown, ReplicatedStorage.Replication
-- feeding newreplication's Dispatch): every effect the server sends (Replication {Effect = ...}) and every one the game
-- fires on its own (shared.repfire - your own moves' local effects) is logged as an EFFECT call with its name, who it's
-- for, its victims and its whole table; it can start a recording (your own, not plumbing like Cooldown / MouseData);
-- workspace.Thrown is the effects folder; effects put in a Folder / an empty Model are placed by their first part
-- (they were dropped as having no position); Source also looks in newreplication.Assets; Live's NPCs are characters.
-- 3.14: a swing the game plays twice at once (one copy stops straight away) is logged once - M1s came out doubled.
-- 3.13: a Combat tab - one button per thing to log (M1 chain hit / miss, downslam, uppercut, each dash direction,
-- block / parry, other): it starts on your next input, stops by itself when you're done, and is labelled; Guided runs
-- through all of them in turn; Copy breakdown (just the combat part) and Export .txt (the full logs). Attacks the game
-- keeps its animations for under its Animate script are no longer taken for walk / idle; and the real reason your
-- animations went missing (3.10-3.12): a check on effect rigs errored on every animation while recording - fixed;
-- any of yours seen playing but not caught are filled in from AllTracks; AllTracks' LastAt fixed.
-- 3.12: M1 / combo logging - every swing of a chain (its input / on-screen button, M1 number, downslam in the air, uppercut
-- with jump held, dash, hit or miss, damage, reactions, knockback, lunge, its sounds / effects / hitboxes, the gaps and the
-- reset after); Dashes (direction, distance, speed); Inputs (keys, clicks, taps, on-screen buttons); Weapons (tools / swords /
-- axes / gloves on you: the joint and its C0 / C1, where it sits, its meshes, a builder, its swing path from your root 30x a
-- second, anything switched on in it, drawn / put away / moved hand); EffectChanges / ScreenChanges (every property set on an
-- effect after it appeared, frame by frame - tweens, emitters on / off, colours, sizes, moves, things added inside it - and on
-- ColorCorrection / Bloom / Blur / Lighting / the camera); effect motion sampled for 3s with rotation.
-- 3.11: animations are seen on every Animator in a character (not only the Humanoid's), any track playing that the
-- game never announced is picked up within 0.1s, and every recording lists AllTracks - every animation seen playing on
-- you / them, polled straight from their Animators - and AnimSetup (how your character is animated there).
-- 3.10: a rig that isn't anyone's character is logged (with its builder) the first time it animates near you - Hero's
-- ANIMATEABLEBUILDING is brought in with the city long before you get there.
-- 3.9: a rig the game brings in far away (Hero's ANIMATEABLEBUILDING in the city) is logged when it comes in range;
-- a map used again is logged again in each recording.
-- 3.8: effects that only came into range a moment after they appeared (welded on / moved into place a frame later -
-- Hero's setuppart, part pools), or that were only ever :Emit()ted, are logged too (True Evil's startup dust, arms...)
-- 3.7: rigs the game brings in that aren't characters (Hero's ANIMATEABLEBUILDING) are logged as effects too (with
-- builders); a recording isn't named after the game's plumbing (PlaySound, MauioShake...) any more.
-- 3.6: World CFrames on effects / your path / victims; Teleports; Maps (Hero's city); Source = the template each
-- effect was cloned from; EffectAnimations (wings, hands, buildings); CharacterCopies; pooled parts (Pooled = true);
-- HeroCalls / HeroCutscenes (exact camera keyframes) / QTE (its sounds kept out of Sounds); effects that appeared
-- just before a teleport are no longer lost

local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local HS = game:GetService("HttpService")
local LIGHT = game:GetService("Lighting")
local SND = game:GetService("SoundService")
local REP = game:GetService("ReplicatedStorage")
local KSP = game:GetService("KeyframeSequenceProvider")
local LP = P.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local GENV = (typeof(getgenv) == "function" and getgenv()) or _G
if GENV.__MoveLogger then pcall(GENV.__MoveLogger.destroy) end
local Self = {}
GENV.__MoveLogger = Self
local Bag, ownGui, LoggedRoot = {}
local function cn(c) Bag[#Bag + 1] = c return c end
function Self.destroy()
	for _, c in pairs(Bag) do pcall(function() c:Disconnect() end) end
	table.clear(Bag)
	local hk = Self.hk
	if hk then hk.on = false if hk.restore then hk.restore() end end
	if Self.tsbRestore then pcall(Self.tsbRestore) end
	-- (3.35) every adapter's wrappers (Strike / JSDD / Kage...), not just Myo's
	for k, f in pairs(Self) do
		if k ~= "tsbRestore" and type(k) == "string" and string.sub(k, -7) == "Restore" and type(f) == "function" then pcall(f) end
	end
	pcall(function() RS:UnbindFromRenderStep("MLCam2") end)
	if ownGui then pcall(function() ownGui:Destroy() end) end
	GENV.__MoveLogger = nil
end
local function sec(n, f)
	local ok, e = pcall(f)
	if not ok then warn("[ML] " .. n .. ": " .. tostring(e)) end
end

local C = {
	Radius = 150, VRadius = 45, Preroll = 0.4, IdleStop = 2, MaxLen = 30, MinLen = 0.3, AutoArm = true,
	StartOnAnim = true, StartOnRemote = false, IgnoreCore = true, Others = true, Vel = true, Touches = true,
	Clone = true, Terrain = true, Motion = true, Tags = true, Attrs = true, Dummies = true, RepSpy = true,
	Remotes = true, Cam = true, Screen = true, Adv = false, Debug = false, MaxClones = 200, StartOnFx = true, Hooks = true, Templates = true, Zip = false, ZipOver = 120000,
	RIgnore = "Chat,Message,Mute,Channel,Ping,Leaderboard,Cosmetic,Title,Notif,Mouse,Aim,Position,Cframe",
	SIgnore = "Running,Jumping,FreeFall,Landing,Swimming,Climbing,GettingUp,Died,Splash,Music,Theme,Ambience",
	Spike = 12, Phase = 4, Shake = 0.35, MaxEv = 8000, HitPreroll = 4,
	Combo = true, ComboGap = 1.3, Inputs = true, Weapons = true, Changes = true, ChangeLife = 8, MaxChanges = 12000,
	-- (3.16) performance: the defaults capture exactly what 3.15 did (0 = every frame)
	LiveFeed = true, FeedHz = 6, JobMs = 3, ExportMs = 6, AnimPollHz = 10, FxSampleHz = 0, VelHz = 0, ChangeHz = 30,
	WatchMax = 300, TreeNodes = 1500, MaxPre = 500, AutoMoves = true, HideWhileRec = false, ScanSpread = true,
	PerfHud = true, SaveSettings = true,
	-- (3.22) RED: its action keys for the Auto tab (your own binds - change them if yours differ), and logging what you send
	RedKeys = "MELEE=MouseButton1,GUN=MouseButton2,PARRY=F,SLIDE=C,DASH=Q,AUGMENT=E,JUMP=Space", RedOwn = false, Precise = true, NBAuto = false, NBDeep = true, NBReturns = true, PWAuto = false,
	-- (3.17) UI logging
	UIWithMoves = false, UIShown = true, UIWatchMax = 800, UITreeNodes = 4000, UIMaxChanges = 30000, UIViewports = true, UISounds = true,
}
-- (3.16) settings saved between runs (executor readfile / writefile)
local CDEF = {}
for k, v in pairs(C) do CDEF[k] = v end
local SETFILE = "MoveLogger_settings.json"
local X = {}
function X.saveSettings()
	if not C.SaveSettings or typeof(writefile) ~= "function" then return end
	X.saveTok = (X.saveTok or 0) + 1
	local tok = X.saveTok
	task.delay(0.5, function()
		if tok ~= X.saveTok then return end
		local out = {}
		for k, v in pairs(C) do if type(v) ~= "table" then out[k] = v end end
		pcall(function() writefile(SETFILE, HS:JSONEncode(out)) end)
	end)
end
function X.loadSettings()
	if typeof(readfile) ~= "function" then return end
	local ok, s = pcall(function()
		if typeof(isfile) == "function" and not isfile(SETFILE) then return nil end
		return readfile(SETFILE)
	end)
	if not ok or type(s) ~= "string" or s == "" then return end
	local ok2, t = pcall(function() return HS:JSONDecode(s) end)
	if not ok2 or type(t) ~= "table" then return end
	if t.SaveSettings == false then C.SaveSettings = false return end
	for k, v in pairs(t) do
		if C[k] ~= nil and type(C[k]) == type(v) then C[k] = v end
	end
end
pcall(X.loadSettings) -- (before anything reads them)

local CATS = { "ANIM", "MARKER", "VELOCITY", "SOUND", "VFX", "EFFECT", "TWEEN", "HITBOX", "MOVE", "HIT", "STATE", "CAMERA", "SCREEN", "REMOTE", "REPLICATION", "WORLD", "INPUT", "WEAPON" }
local CC = {
	ANIM = Color3.fromRGB(120, 160, 255), MARKER = Color3.fromRGB(170, 140, 255), VELOCITY = Color3.fromRGB(90, 230, 220),
	SOUND = Color3.fromRGB(90, 210, 160), VFX = Color3.fromRGB(255, 170, 70), HITBOX = Color3.fromRGB(255, 80, 90),
	MOVE = Color3.fromRGB(80, 200, 255), HIT = Color3.fromRGB(255, 110, 140), STATE = Color3.fromRGB(220, 220, 120),
	CAMERA = Color3.fromRGB(150, 220, 255), SCREEN = Color3.fromRGB(240, 140, 220), REMOTE = Color3.fromRGB(170, 175, 190),
	REPLICATION = Color3.fromRGB(130, 200, 200), WORLD = Color3.fromRGB(255, 225, 120), EFFECT = Color3.fromRGB(255, 120, 200), TWEEN = Color3.fromRGB(200, 170, 110),
	INPUT = Color3.fromRGB(200, 200, 255), WEAPON = Color3.fromRGB(255, 200, 150),
}
local SHOW = {}
for _, c in pairs(CATS) do SHOW[c] = true end
local T = {
	Bg = Color3.fromRGB(14, 15, 20), Pan = Color3.fromRGB(22, 24, 31), Pan2 = Color3.fromRGB(30, 33, 42),
	Stroke = Color3.fromRGB(48, 52, 66), Text = Color3.fromRGB(232, 235, 242), Sub = Color3.fromRGB(140, 146, 165),
	Acc = Color3.fromRGB(118, 136, 255), Rec = Color3.fromRGB(255, 72, 88), Arm = Color3.fromRGB(255, 190, 70),
	Good = Color3.fromRGB(110, 220, 150), Hit = Color3.fromRGB(255, 140, 70),
}

---------------------------------------------------------------------------------------------------
local function now() return os.clock() end
-- (X: made above, with the settings)
function X.srv()
	local ok, v = pcall(workspace.GetServerTimeNow, workspace)
	return ok and v or 0
end
function X.ping()
	local ok, v = pcall(LP.GetNetworkPing, LP)
	return ok and tonumber(v) or nil
end
local function rd(n, d)
	n = tonumber(n) or 0
	if n ~= n or n == math.huge or n == -math.huge then return n == n and n or 0 end
	local m = 10 ^ (d or 2)
	return math.round(n * m) / m
end
local function fn(n, d)
	n = tonumber(n) or 0
	if n ~= n then return "0" end
	if n == math.huge then return "math.huge" end
	if n == -math.huge then return "-math.huge" end
	local s = string.format("%." .. tostring(d or 2) .. "f", n)
	s = string.gsub(s, "%.?0+$", "")
	if s == "-0" or s == "" then s = "0" end
	return s
end
local function v3s(v) return "(" .. fn(v.X) .. ", " .. fn(v.Y) .. ", " .. fn(v.Z) .. ")" end
local function v3l(v) return "Vector3.new(" .. fn(v.X) .. ", " .. fn(v.Y) .. ", " .. fn(v.Z) .. ")" end
local function cfl(cf)
	local p, rx, ry, rz = cf.Position, cf:ToOrientation()
	local b = "CFrame.new(" .. fn(p.X) .. ", " .. fn(p.Y) .. ", " .. fn(p.Z) .. ")"
	if math.abs(rx) + math.abs(ry) + math.abs(rz) < 1e-3 then return b end
	return b .. " * CFrame.fromOrientation(math.rad(" .. fn(math.deg(rx), 1) .. "), math.rad(" .. fn(math.deg(ry), 1) .. "), math.rad(" .. fn(math.deg(rz), 1) .. "))"
end
local function hex(c) return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255)) end
local function rgb(c) return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) } end
local function aid(s) return s and string.match(tostring(s), "%d%d%d%d+") or nil end
local function lst(s)
	local t = {}
	for p in string.gmatch(s or "", "[^,]+") do
		p = string.lower((string.gsub(p, "^%s+", ""):gsub("%s+$", "")))
		if p ~= "" then t[#t + 1] = p end
	end
	return t
end
local function any(n, l)
	n = string.lower(tostring(n))
	for _, p in pairs(l) do if string.find(n, p, 1, true) then return true end end
	return false
end
local function sp(i, d)
	if not i then return "nil" end
	local o, n, k = {}, i, d or 4
	while n and n ~= game and k > 0 do
		table.insert(o, 1, n.Name)
		n, k = n.Parent, k - 1
	end
	if n and n ~= game then table.insert(o, 1, "…") end
	return table.concat(o, ".")
end
local function qs(s) return string.format("%q", tostring(s)) end
local function sf(f, ...)
	local ok, a = pcall(f, ...)
	if ok then return a end
end
-- (heavy logging work runs as jobs: coroutines that stop for the frame once ~3ms are used, and carry on next frame -
-- so dumping an effect with 100+ emitters spreads over a few frames instead of freezing one)
X.jobs, X.jh, X.deadline, X.co = {}, 1, math.huge, nil
function X.jobsLeft() return #X.jobs - X.jh + 1 end
function X.check()
	if X.co and os.clock() > X.deadline and coroutine.running() == X.co then coroutine.yield() end
end
-- (3.3) looping effects: each emitter / beam / trail in a new effect - when it's switched on and off, and how
-- often it's :Emit()ed again (an effect the game keeps going, not just bursts once)
X.loopOf = setmetatable({}, { __mode = "k" })
function X.watchLoops(root, d, born)
	local L = {}
	d.loops = L
	local cs = {}
	local function watch(e)
		if not (e:IsA("ParticleEmitter") or e:IsA("Beam") or e:IsA("Trail")) or X.loopOf[e] then return end
		local r = { name = e.Name, class = e.ClassName, on = e.Enabled and born or nil, off = nil, emits = {} }
		if #L < 60 then L[#L + 1] = r end
		X.loopOf[e] = r
		cs[#cs + 1] = e:GetPropertyChangedSignal("Enabled"):Connect(function()
			if e.Enabled then
				if not r.on or r.off then r.on = r.on or now() r.off = nil end
			elseif r.on and not r.off then
				r.off = now()
			end
		end)
	end
	watch(root)
	for _, e in pairs(root:GetDescendants()) do watch(e) end
	cs[#cs + 1] = root.DescendantAdded:Connect(watch)
	local c
	c = root.AncestryChanged:Connect(function(_, p)
		if p == nil then
			c:Disconnect()
			for _, x in pairs(cs) do x:Disconnect() end
			for _, r in pairs(L) do if r.on and not r.off then r.off = now() end end
		end
	end)
end
-- (what's looping in an effect: on for a while, or emitted again and again)
function X.loopList(d, t0)
	local o = {}
	for _, r in pairs(d.loops or {}) do
		local n = #r.emits
		local onFor = r.on and ((r.off or now()) - r.on) or 0
		if onFor > 0.15 or n >= 3 then
			local every = n >= 2 and (r.emits[n] - r.emits[1]) / (n - 1) or 0
			o[#o + 1] = string.format("{ Name = %q, Class = %q, On = %s, Off = %s, Emits = %d, Every = %s }", r.name, r.class,
				r.on and string.format("%.3f", math.max(0, r.on - t0)) or "nil", r.off and string.format("%.3f", math.max(0, r.off - t0)) or "nil", n,
				string.format("%.3f", every))
		end
	end
	return o
end
-- (3.16) every descendant of root, a branch at a time - inside a job it pauses for the frame when its time is up
function X.walk(root, f)
	local stack, n = { root }, 0
	while #stack > 0 do
		local x = table.remove(stack)
		local ok, kids = pcall(x.GetChildren, x)
		if ok then
			for _, c in ipairs(kids) do
				n = n + 1
				if n % 300 == 0 then X.check() end
				f(c)
				stack[#stack + 1] = c
			end
		end
	end
end
function X.job(fn, ...)
	X.jobs[#X.jobs + 1] = { coroutine.create(fn), table.pack(...) }
end
function X.pump(budget)
	if X.pumping then return end -- (one pump at a time: a job never resumes inside another)
	X.pumping = true
	X.deadline = os.clock() + budget
	local q = X.jobs
	while X.jh <= #q do
		local j = q[X.jh]
		X.co = j[1]
		local ok, err = coroutine.resume(j[1], table.unpack(j[2], 1, j[2].n))
		X.co = nil
		if not ok and C.Debug then warn("[ML] job: " .. tostring(err)) end
		if coroutine.status(j[1]) == "dead" then
			q[X.jh] = false
			X.jh = X.jh + 1
		else
			break -- (it paused: the frame's budget is used up)
		end
		if os.clock() > X.deadline then break end
	end
	-- (the queue's spent front dropped now and then - not one shift per job)
	if X.jh > #q then
		table.clear(q)
		X.jh = 1
	elseif X.jh > 512 then
		X.jobs = table.move(q, X.jh, #q, 1, {})
		X.jh = 1
	end
	X.deadline = math.huge
	X.pumping = false
end
-- (finish everything now - when a recording ends)
function X.drain()
	local guard = 0
	while X.jobsLeft() > 0 and guard < 100000 do
		guard = guard + 1
		X.pump(math.huge)
	end
end
-- (3.16) the same, a few ms a frame - for when the caller can wait (finishing a recording): no freeze
function X.drainSoft()
	local guard = 0
	while X.jobsLeft() > 0 and guard < 100000 do
		guard = guard + 1
		X.pump(math.max(C.ExportMs, 2) / 1000)
		if X.jobsLeft() > 0 then
			if coroutine.isyieldable() then task.wait() else X.drain() end
		end
	end
end
-- (3.16) long builds (a block's text, an export): a short wait each few ms, so the game keeps running
X.expOn, X.expDeadline = 0, 0
function X.breathe()
	if X.expOn > 0 and os.clock() > X.expDeadline and coroutine.isyieldable() then
		task.wait()
		X.expDeadline = os.clock() + math.max(C.ExportMs, 1) / 1000
	end
end
function X.build(f, ...)
	X.expOn = X.expOn + 1
	X.expDeadline = os.clock() + math.max(C.ExportMs, 1) / 1000
	local r = table.pack(pcall(f, ...))
	X.expOn = X.expOn - 1
	return table.unpack(r, 1, r.n)
end
local function idx(i, p) return i[p] end
local function gp(i, p)
	if X.co then X.check() end
	local ok, v = pcall(idx, i, p)
	if ok then return v end
	return nil
end
local function g(f)
	return function(...)
		local ok, e = pcall(f, ...)
		if not ok and C.Debug then warn("[ML] " .. tostring(e)) end
	end
end
local TRACKED -- (3.16: the tracked characters, set below - looked up before asking each Model for a Humanoid)
local function chOf(i)
	local n = i
	while n and n ~= workspace and n ~= game do
		if TRACKED and TRACKED[n] then return n end
		if n:IsA("Model") and n:FindFirstChildOfClass("Humanoid") then return n end
		n = n.Parent
	end
end
local function rootOf(m)
	if not m then return nil end
	return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Torso")
end
local function me() return LP.Character end
local function isMe(m)
	if not m then return false end
	local c = LP.Character
	if m == c then return true end
	if c and m:IsDescendantOf(c) then return true end
	if P:GetPlayerFromCharacter(m) == LP then return true end
	return m.Name == LP.Name or m.Name == LP.DisplayName
end
local function myRoot() return rootOf(LP.Character) end
local function posOf(i)
	if not i then return nil end
	if i:IsA("BasePart") then return i.Position end
	if i:IsA("Attachment") then return gp(i, "WorldPosition") end
	if i:IsA("Model") or i:IsA("Folder") then
		-- (3.15: a Folder / a Model with no parts of its own yet is where the first thing in it is - TSB-style games put
		-- their effects in a Folder in workspace.Thrown: they used to have no position and were dropped)
		local bp = (not (i:IsA("Model") and i.PrimaryPart)) and i:FindFirstChildWhichIsA("BasePart", true) or nil
		if i:IsA("Model") and (i.PrimaryPart or bp) then
			local cf = sf(function() return i:GetPivot() end)
			if cf then return cf.Position end
		end
		if bp then return bp.Position end
		local at = i:FindFirstChildWhichIsA("Attachment", true)
		if at then
			local wp = gp(at, "WorldPosition")
			if wp then return wp end
		end
		if i:IsA("Model") then
			local cf = sf(function() return i:GetPivot() end)
			if cf and cf.Position.Magnitude > 0.01 then return cf.Position end
		end
	end
	local p = i.Parent
	if p and p ~= workspace and p ~= game then return posOf(p) end
end
local function cfOf(i)
	if i:IsA("BasePart") then return i.CFrame end
	if i:IsA("Attachment") then return gp(i, "WorldCFrame") end
	if i:IsA("Model") then return sf(function() return i:GetPivot() end) end
end
local function l2(cf)
	local r = myRoot()
	if r and cf then
		-- (3.1: a world effect is measured from where your root was when it appeared, not when it got processed)
		local at = X and X.bornT and X.rootAt and X.rootAt(X.bornT)
		return (at or r.CFrame):ToObjectSpace(cf)
	end
end
local function ldir(v)
	local r = myRoot()
	return r and r.CFrame:VectorToObjectSpace(v) or v
end
local function dw(v)
	local o = {}
	if math.abs(v.Z) >= 0.5 then o[#o + 1] = (v.Z < 0 and "fwd " or "back ") .. fn(math.abs(v.Z), 1) end
	if math.abs(v.Y) >= 0.5 then o[#o + 1] = (v.Y > 0 and "up " or "down ") .. fn(math.abs(v.Y), 1) end
	if math.abs(v.X) >= 0.5 then o[#o + 1] = (v.X > 0 and "right " or "left ") .. fn(math.abs(v.X), 1) end
	return #o > 0 and table.concat(o, ", ") or "0"
end
local function seqD(s)
	if s == nil then return nil end
	local t = typeof(s)
	if t == "NumberSequence" then
		local o = {}
		for _, k in pairs(s.Keypoints) do o[#o + 1] = { time = rd(k.Time, 4), value = rd(k.Value, 4), envelope = rd(k.Envelope, 4) } end
		return { kind = "number", keypoints = o }
	elseif t == "ColorSequence" then
		local o = {}
		for _, k in pairs(s.Keypoints) do o[#o + 1] = { time = rd(k.Time, 4), color = hex(k.Value), rgb = rgb(k.Value) } end
		return { kind = "color", keypoints = o }
	elseif t == "NumberRange" then
		return { kind = "range", min = rd(s.Min, 4), max = rd(s.Max, 4) }
	end
	return tostring(s)
end
local function seqT(d)
	if type(d) ~= "table" then return tostring(d) end
	if d.kind == "range" then return fn(d.min, 3) .. "–" .. fn(d.max, 3) end
	if d.kind == "color3" then return tostring(d.hex) end
	if d.kind == "enum" then return tostring(d.value) end
	local o = {}
	for _, k in pairs(d.keypoints or {}) do
		o[#o + 1] = fn(k.time, 2) .. ":" .. tostring(k.value or k.color)
	end
	return table.concat(o, " → ")
end
local function seqS(s)
	if s == nil then return "?" end
	local t = typeof(s)
	if t == "NumberRange" then return fn(s.Min, 3) .. "–" .. fn(s.Max, 3) end
	if t == "ColorSequence" then
		local o = {}
		for _, k in pairs(s.Keypoints) do o[#o + 1] = fn(k.Time, 2) .. ":" .. hex(k.Value) end
		return table.concat(o, " → ")
	end
	if t == "NumberSequence" then
		local o = {}
		for _, k in pairs(s.Keypoints) do o[#o + 1] = fn(k.Time, 2) .. ":" .. fn(k.Value, 3) end
		return table.concat(o, " → ")
	end
	return tostring(s)
end
local function ser(v, d, seen)
	d = d or 0
	local t = typeof(v)
	if t == "nil" then return "nil"
	elseif t == "boolean" then return tostring(v)
	elseif t == "number" then return fn(v, 3)
	elseif t == "string" then
		return #v > 90 and (string.format("%q", string.sub(v, 1, 90)) .. "…") or string.format("%q", v)
	elseif t == "Vector3" then return "V3" .. v3s(v)
	elseif t == "CFrame" then
		local l = l2(v)
		return "CF" .. v3s(v.Position) .. (l and (" [you→" .. v3s(l.Position) .. "]") or "")
	elseif t == "Color3" then return hex(v)
	elseif t == "NumberSequence" or t == "ColorSequence" or t == "NumberRange" then return "[" .. seqS(v) .. "]"
	elseif t == "EnumItem" then return tostring(v)
	elseif t == "buffer" then
		local n = buffer.len(v)
		return "buffer[" .. n .. "]" .. (n >= 4 and ("<u32 " .. buffer.readu32(v, 0) .. ">") or "")
	elseif t == "UDim2" then return string.format("UDim2(%s,%s,%s,%s)", fn(v.X.Scale, 3), fn(v.X.Offset), fn(v.Y.Scale, 3), fn(v.Y.Offset))
	elseif t == "Instance" then
		return chOf(v) == me() and ("<YOU" .. (v ~= chOf(v) and ("." .. v.Name) or "") .. ">") or ("<" .. v.ClassName .. " " .. sp(v, 3) .. ">")
	elseif t == "table" then
		seen = seen or {}
		if seen[v] then return "<cycle>" end
		if d >= 3 then return "{…}" end
		seen[v] = true
		local o, n = {}, 0
		for k, x in pairs(v) do
			n = n + 1
			if n > 14 then o[#o + 1] = "…" break end
			o[#o + 1] = (type(k) == "number" and ser(x, d + 1, seen)) or (tostring(k) .. "=" .. ser(x, d + 1, seen))
		end
		seen[v] = nil
		return "{" .. table.concat(o, ", ") .. "}"
	end
	return "<" .. t .. ">"
end
local function plain(v, d)
	d = d or 0
	local t = typeof(v)
	if t == "number" then return rd(v, 4)
	elseif t ~= "table" then
		if t == "Vector3" then return { rd(v.X, 3), rd(v.Y, 3), rd(v.Z, 3) } end
		if t == "CFrame" then
			local x, y, z = v:ToOrientation()
			return { pos = { rd(v.X, 3), rd(v.Y, 3), rd(v.Z, 3) }, rot = { rd(math.deg(x), 2), rd(math.deg(y), 2), rd(math.deg(z), 2) } }
		end
		if t == "Color3" then return hex(v) end
		return v
	end
	if d > 7 then return "{…}" end
	local o = {}
	for k, x in pairs(v) do o[type(k) == "number" and k or tostring(k)] = plain(x, d + 1) end
	return o
end

local MOVERS = {
	BodyVelocity = true, BodyPosition = true, BodyGyro = true, BodyForce = true, BodyAngularVelocity = true, BodyThrust = true,
	LinearVelocity = true, AlignPosition = true, AlignOrientation = true, VectorForce = true, AngularVelocity = true, Torque = true,
}
local VIS = {
	ParticleEmitter = true, Beam = true, Trail = true, Highlight = true, PointLight = true, SpotLight = true, SurfaceLight = true,
	Explosion = true, Fire = true, Smoke = true, Sparkles = true, BillboardGui = true, SurfaceGui = true,
}
local HBNAMES = { "hitbox", "hit box", "hurtbox", "hit_box", "hbox", "damagebox", "damagearea", "aoe", "hb" }

---------------------------------------------------------------------------------------------------
local Rec = { state = "idle", t0 = 0, events = {}, pre = {}, preH = 1, victims = {}, lastAct = 0, path = {}, vpaths = {}, count = 0,
	adv = false, phase = "hit", noVic = false, hitAt = nil }
X.cnt = {} -- (3.16: events per category while recording - counted as they come)
local Hist, Sel = {}, 0
local UI, Hooks = {}, {}

local log, markV, isHB, hookHB, describe, dumpE, dumpMesh, dumpSnd, eText
local trackChar, hookSnd, hookRem, arm, setState, startRec, stopRec, hitPhase
local toast, copyText

local function mine(i)
	if not i then return false end
	if ownGui and (i == ownGui or i:IsDescendantOf(ownGui)) then return true end
	return LoggedRoot ~= nil and i:IsDescendantOf(LoggedRoot)
end
local function inR(p)
	local r = myRoot()
	return r ~= nil and p ~= nil and (p - r.Position).Magnitude <= C.Radius
end
local function wname(m)
	if not m then return "WORLD" end
	return isMe(m) and "YOU" or m.Name
end
local function inScope(m)
	if not m then return false end
	if isMe(m) or Rec.victims[m] then return true end
	if not C.Others then return false end
	local r = rootOf(m)
	return r ~= nil and inR(r.Position)
end

function log(cat, who, text, data)
	if Rec.state == "idle" then return nil end
	local ev = { t = now(), st = X.srv(), cat = cat, who = wname(who), model = who, text = text, data = data or {} }
	if who and who ~= me() and Rec.victims[who] then ev.victim = true end
	if Rec.state == "armed" then
		-- (3.16: a ring - the front moves on instead of shifting the whole list for each event)
		local pre = Rec.pre
		pre[#pre + 1] = ev
		local h = Rec.preH or 1
		local cut = ev.t - math.max(C.Preroll, C.HitPreroll or 0)
		while h <= #pre and (pre[h].t < cut or #pre - h + 1 > C.MaxPre) do
			pre[h] = false
			h = h + 1
		end
		if h > 256 then
			Rec.pre = table.move(pre, h, #pre, 1, {})
			h = 1
		end
		Rec.preH = h
	else
		if #Rec.events >= C.MaxEv then return ev end
		Rec.events[#Rec.events + 1] = ev
		X.cnt[cat] = (X.cnt[cat] or 0) + 1
		if who == nil or who == me() or ev.victim then Rec.lastAct = ev.t end
		-- (3.20: the last thing YOU did - an Auto-tab recording ends on this, not on a dummy still flopping about)
		if who == me() and cat ~= "CAMERA" and cat ~= "SCREEN" and cat ~= "WORLD" and cat ~= "SOUND" and cat ~= "STATE" then X.meAt = ev.t end
		-- (3.16: the live feed just notes it; the window redraws a few times a second)
		if Hooks.onEvent then pcall(Hooks.onEvent, ev) end
	end
	return ev
end

function markV(m, why)
	if not m or isMe(m) or Rec.noVic then return nil end
	local ex = Rec.victims[m]
	if ex then
		if why then ex[why] = true end
		return ex
	end
	local r = rootOf(m)
	if r and not inR(r.Position) then return nil end
	local e = { name = m.Name, firstAt = now() }
	if why then e[why] = true end
	Rec.victims[m] = e
	for _, ev in pairs(Rec.events) do if ev.model == m then ev.victim = true end end
	log("STATE", m, "victim tracked (" .. tostring(why) .. ")", { kind = "victimStart", reason = why })
	return e
end

---------------------------------------------------------------------------------------------------
local kfs = {}
local function fetch(id)
	if kfs[id] ~= nil then return end
	kfs[id] = false
	task.spawn(g(function()
		local ok, s = pcall(function() return KSP:GetKeyframeSequenceAsync("rbxassetid://" .. tostring(id)) end)
		if not ok or not s then return end
		local info = { markers = {}, len = 0 }
		pcall(function()
			for _, kf in pairs(s:GetKeyframes()) do
				info.len = math.max(info.len, kf.Time)
				for _, m in pairs(kf:GetMarkers()) do info.markers[#info.markers + 1] = { name = m.Name, time = kf.Time, value = m.Value } end
			end
		end)
		table.sort(info.markers, function(a, b) return a.time < b.time end)
		kfs[id] = info
		pcall(function() s:Destroy() end)
	end))
end
local live = {}
local function isCore(tr, m)
	if tr.Priority == Enum.AnimationPriority.Core then return true end
	if tr.Looped and (tr.Priority == Enum.AnimationPriority.Idle or tr.Priority == Enum.AnimationPriority.Movement) then return true end
	-- (3.13: an attack - Action priority or above, not looped - is never walk / idle, wherever the game keeps its
	-- Animation (some keep their M1s under the character's Animate script))
	if not tr.Looped and tr.Priority.Value >= Enum.AnimationPriority.Action.Value then return false end
	local a = tr.Animation
	if not a then return false end
	local n = a.Parent
	while n and n ~= m do
		if n.Name == "Animate" then return true end
		n = n.Parent
	end
	return false
end

local function onAnim(m, tr, already)
	if Rec.state == "idle" or not inScope(m) then return end
	if C.IgnoreCore and isCore(tr, m) then
		if m == me() and not already then X.skipped = (X.skipped or 0) + 1 end
		return
	end
	if live[tr] then return end
	local a = tr.Animation
	local id = a and aid(a.AnimationId) or "?"
	if not already and m == me() and Rec.state == "armed" and C.StartOnAnim and tr.Priority.Value >= Enum.AnimationPriority.Action.Value then
		startRec("animation " .. (a and a.Name or id), "startup")
	end
	if m ~= me() then markV(m, "animation") end
	-- (3.10: a rig that isn't anyone's character (Hero's ANIMATEABLEBUILDING) - logged as an effect, with its builder,
	-- the first time it animates near you: it may have been brought in long before, far away)
	-- (3.13: FXSET is declared further down - read through X, or every animation errored here while recording)
	if Rec.state == "recording" and X.rigFx and X.FXSET and not X.FXSET[m] and not X.rigDone[m] and P:GetPlayerFromCharacter(m) == nil
		and not P:FindFirstChild(m.Name) and not isMe(m) and not any(m.Name, { "dummy", "training", "target" })
		and not (X.live and m.Parent == X.live) then
		X.rigDone[m] = true
		X.rigFx[m] = true
		pcall(X.lateFx, m, now())
	end
	fetch(id)
	local d = { id = id, name = a and a.Name or "?", priority = tr.Priority.Name, looped = tr.Looped, speed = rd(tr.Speed, 3), length = rd(tr.Length, 3) }
	-- (3.33: its length reads 0 until it has loaded - read again a moment later and when it stops)
	if d.length <= 0 then
		task.delay(0.25, function() pcall(function() if d.length <= 0 then d.length = rd(tr.Length, 3) end end) end)
		task.delay(1, function() pcall(function() if d.length <= 0 then d.length = rd(tr.Length, 3) end end) end)
	end
	-- (3.22: RED's viewmodel - the first-person arms in the camera - plays your own animations there)
	if X.animHost then d.viewmodel = X.animHost end
	if m == me() then pcall(X.animState, d) end
	local since = 0
	do
		local spd, tp = tr.Speed, tr.TimePosition
		local ok = not (spd ~= spd or spd == math.huge or spd <= 0.01)
		if already then
			since = ok and tp / spd or 0
			d.already, d.timePosition = true, rd(tp, 3)
		elseif ok and tp > 0.01 and (tr.Length <= 0 or tp < tr.Length) then
			-- (it reached us already this far in: it started on the server / another screen that much earlier)
			since = tp / spd
			d.lagCompensated = rd(since, 3)
		end
	end
	-- (the same animation started twice on one character within a frame or two: one is a copy - keep one)
	for otr, a in pairs(live) do
		if otr ~= tr and a.model == m and a.ev.data.id == id and math.abs((now() - since) - (a.start or a.t0)) < 0.08 then
			return
		end
	end
	-- (3.14: the same one again within 0.15s of the last time it started - the game played it twice (one stops at once),
	-- or it was found playing a moment late - is the same swing: one entry, the longest it played)
	X.recentA = X.recentA or {}
	X.dupTr = X.dupTr or setmetatable({}, { __mode = "k" })
	local rkey = tostring(m) .. "|" .. id
	local prev = X.recentA[rkey]
	local startT = now() - since
	if prev and Rec.state == "recording" and math.abs(startT - prev.start) < 0.15 then
		X.dupTr[tr] = true
		tr.Stopped:Once(g(function()
			local p = rd(now() - prev.start, 3)
			if p > (prev.d.played or 0) then prev.d.played = p end
		end))
		return
	end
	if X.dupTr[tr] then return end
	local ev = log("ANIM", m, (already and "≡ (already playing, from ~" .. fn(since, 2) .. "s before) " or "▶ ") .. (d.viewmodel and ("[viewmodel " .. d.viewmodel .. "] ") or "") .. d.name .. " rbxassetid://" .. id .. " (" .. d.priority .. (d.looped and ", looped" or "") .. ", speed " .. fn(d.speed, 2) .. ")", d)
	if not ev then return end
	if since > 0 then ev.t = ev.t - since end
	local t0, cons = now(), {}
	live[tr] = { ev = ev, model = m, speed = tr.Speed, t0 = t0, tp = 0, start = ev.t }
	X.recentA[rkey] = { start = ev.t, d = d, ev = ev }
	local function add(c) cons[#cons + 1] = c end
	add(tr.KeyframeReached:Connect(g(function(n)
		log("MARKER", m, "◆ keyframe '" .. n .. "' @" .. fn(tr.TimePosition, 3) .. "s (" .. d.name .. ")", { anim = id, name = n, kind = "keyframe", at = rd(tr.TimePosition, 3) })
	end)))
	add(tr.DidLoop:Connect(g(function(c)
		log("ANIM", m, "↻ " .. d.name .. " looped x" .. c .. " @" .. fn(tr.TimePosition, 2) .. "s", { anim = id, kind = "loop", count = c })
	end)))
	local function markers()
		local info = kfs[id]
		if not info or d.markers then return end
		d.markers = {}
		local seen = {}
		for _, mk in pairs(info.markers) do
			d.markers[#d.markers + 1] = { name = mk.name, time = rd(mk.time, 3) }
			if not seen[mk.name] then
				seen[mk.name] = true
				add(tr:GetMarkerReachedSignal(mk.name):Connect(g(function(p)
					log("MARKER", m, "◆ marker '" .. mk.name .. "' @" .. fn(tr.TimePosition, 3) .. "s" .. (p and p ~= "" and (" = " .. tostring(p)) or "") .. " (" .. d.name .. ")",
						{ anim = id, name = mk.name, param = p, kind = "marker", at = rd(tr.TimePosition, 3) })
				end)))
			end
		end
	end
	markers()
	if not kfs[id] then
		task.spawn(g(function()
			for _ = 1, 40 do
				task.wait(0.05)
				if kfs[id] then markers() break end
			end
		end))
	end
	local live_start = ev.t
	tr.Stopped:Once(g(function()
		for _, c in pairs(cons) do c:Disconnect() end
		live[tr] = nil
		if d.length <= 0 then pcall(function() d.length = rd(tr.Length, 3) end) end
		d.played = math.max(d.played or 0, rd(now() - (live_start or t0), 3))
		log("ANIM", m, "■ " .. d.name .. " stopped after " .. fn(d.played, 3) .. "s", { id = id, name = d.name, kind = "stop", played = d.played })
	end))
end

local function snapTracks(m)
	if not m then return end
	local h = m:FindFirstChildOfClass("Humanoid")
	local an = h and h:FindFirstChildOfClass("Animator")
	if not an then return end
	for _, tr in pairs(sf(function() return an:GetPlayingAnimationTracks() end) or {}) do
		pcall(onAnim, m, tr, true)
	end
end

---------------------------------------------------------------------------------------------------
-- exhaustive effect dump: every readable property, every asset id, every colour
---------------------------------------------------------------------------------------------------
local EPROPS = {
	"Enabled", "Texture", "Color", "Size", "Transparency", "Lifetime", "Rate", "Speed", "SpreadAngle", "Rotation", "RotSpeed",
	"Acceleration", "Drag", "VelocityInheritance", "VelocityInheritence", "Brightness", "FlipbookMode", "LightEmission", "LightInfluence", "ZOffset", "EmissionDirection",
	"Shape", "ShapeStyle", "ShapeInOut", "ShapePartial", "Squash", "Orientation", "LockedToPart", "TimeScale", "WindAffectsDrag",
	"FlipbookLayout", "FlipbookFramerate", "FlipbookStartRandom", "FlipbookStartFrame", "FlipbookParticleCount",
}
local BPROPS = { "Enabled", "Texture", "TextureLength", "TextureMode", "TextureSpeed", "Color", "Transparency", "Width0", "Width1",
	"CurveSize0", "CurveSize1", "Segments", "LightEmission", "LightInfluence", "FaceCamera", "ZOffset", "Attachment0", "Attachment1" }
local TPROPS = { "Enabled", "Texture", "TextureLength", "TextureMode", "Color", "Transparency", "Lifetime", "WidthScale",
	"MinLength", "LightEmission", "FaceCamera", "Attachment0", "Attachment1" }
local MPROPS = { "MeshId", "TextureId", "TextureID", "MeshType", "Scale", "Offset", "VertexColor", "RenderFidelity",
	"ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap", "AlphaMode", "Texture", "Transparency", "Color", "Material" }
local SPROPS = { "SoundId", "Volume", "PlaybackSpeed", "Looped", "Playing", "TimePosition", "RollOffMode",
	"RollOffMinDistance", "RollOffMaxDistance", "EmitterSize", "PlayOnRemove", "TimeLength" }
local NOISE = {
	Name = true, Parent = true, ClassName = true, Archivable = true, RobloxLocked = true, Sandboxed = true,
	SecurityCapabilities = true, UniqueId = true, Attributes = true, AttributesSerialize = true, Tags = true,
	HistoryId = true, SourceAssetId = true, InternalSize = true,
}

---------------------------------------------------------------------------------------------------
-- rebuildable trees: an effect written out as the instances it's made of (every part / attachment / emitter /
-- beam / trail / mesh / light, where each sits, every property a script can set) - so the log alone rebuilds it
local TREEPROPS = {
	-- (3.33: CFrame - from the builder's root - so loose parts land where they were; MeshSize / InitialSize - the mesh's
	-- own size, Roblox scales it by Size / InitialSize: without it a rebuilt mesh comes out the wrong size)
	BasePart = { "Size", "CFrame", "Color", "Material", "MaterialVariant", "Transparency", "Reflectance", "CastShadow", "Anchored", "CanCollide", "CanQuery", "CanTouch",
		"Massless", "Shape", "CollisionGroup", "Locked", "RootPriority" },
	MeshPart = { "MeshId", "TextureID", "RenderFidelity", "DoubleSided", "MeshSize", "InitialSize", "CollisionFidelity" },
	Model = { "WorldPivot", "LevelOfDetail", "ModelStreamingMode" },
	Humanoid = { "RigType", "MaxHealth", "Health", "WalkSpeed", "JumpPower", "JumpHeight", "UseJumpPower", "HipHeight", "AutoRotate", "DisplayName",
		"DisplayDistanceType", "HealthDisplayType", "NameDisplayDistance", "HealthDisplayDistance", "RequiresNeck", "BreakJointsOnDeath", "EvaluateStateMachine" },
	Shirt = { "ShirtTemplate", "Color3" }, Pants = { "PantsTemplate", "Color3" }, ShirtGraphic = { "Graphic", "Color3" },
	BodyColors = { "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" },
	CharacterMesh = { "BodyPart", "MeshId", "BaseTextureId", "OverlayTextureId" },
	Accessory = { "AccessoryType" }, Accoutrement = { "AttachmentPoint" },
	Tool = { "Grip", "RequiresHandle", "CanBeDropped", "ToolTip", "TextureId", "ManualActivationOnly", "Enabled" },
	ProximityPrompt = { "ActionText", "ObjectText", "HoldDuration", "KeyboardKeyCode", "GamepadKeyCode", "MaxActivationDistance", "RequiresLineOfSight",
		"Style", "Exclusivity", "UIOffset", "Enabled", "ClickablePrompt", "AutoLocalize" },
	ClickDetector = { "MaxActivationDistance", "CursorIcon" },
	SoundEffect = { "Enabled", "Priority" },
	ReverbSoundEffect = { "DecayTime", "Density", "Diffusion", "DryLevel", "WetLevel" },
	EqualizerSoundEffect = { "HighGain", "MidGain", "LowGain" },
	PitchShiftSoundEffect = { "Octave" }, DistortionSoundEffect = { "Level" },
	ChorusSoundEffect = { "Depth", "Mix", "Rate" }, FlangeSoundEffect = { "Depth", "Mix", "Rate" }, TremoloSoundEffect = { "Depth", "Duty", "Frequency" },
	EchoSoundEffect = { "Delay", "DryLevel", "Feedback", "WetLevel" },
	CompressorSoundEffect = { "Attack", "GainMakeup", "Ratio", "Release", "Threshold", "SideChain" },
	SoundGroup = { "Volume" },
	BallSocketConstraint = { "Attachment0", "Attachment1", "LimitsEnabled", "UpperAngle", "TwistLimitsEnabled", "TwistLowerAngle", "TwistUpperAngle", "Restitution", "MaxFrictionTorque" },
	HingeConstraint = { "Attachment0", "Attachment1", "ActuatorType", "LimitsEnabled", "LowerAngle", "UpperAngle", "AngularVelocity", "MotorMaxTorque", "AngularSpeed", "ServoMaxTorque", "TargetAngle" },
	RopeConstraint = { "Attachment0", "Attachment1", "Length", "Restitution", "Visible", "Thickness", "Color" },
	RodConstraint = { "Attachment0", "Attachment1", "Length", "Visible", "Thickness", "Color" },
	SpringConstraint = { "Attachment0", "Attachment1", "FreeLength", "Stiffness", "Damping", "MaxForce", "Visible", "Coils", "Radius", "Thickness", "Color" },
	NoCollisionConstraint = { "Part0", "Part1" }, RigidConstraint = { "Attachment0", "Attachment1" },
	AlignPosition = { "Attachment0", "Attachment1", "Mode", "Position", "MaxForce", "MaxVelocity", "Responsiveness", "RigidityEnabled", "ApplyAtCenterOfMass" },
	AlignOrientation = { "Attachment0", "Attachment1", "Mode", "CFrame", "MaxTorque", "MaxAngularVelocity", "Responsiveness", "RigidityEnabled", "PrimaryAxisOnly" },
	LinearVelocity = { "Attachment0", "VectorVelocity", "LineVelocity", "PlaneVelocity", "RelativeTo", "VelocityConstraintMode", "MaxForce", "ForceLimitMode", "ForceLimitsEnabled" },
	AngularVelocity = { "Attachment0", "AngularVelocity", "MaxTorque", "RelativeTo" },
	VectorForce = { "Attachment0", "Force", "RelativeTo", "ApplyAtCenterOfMass" },
	BodyPosition = { "Position", "MaxForce", "P", "D" }, BodyGyro = { "CFrame", "MaxTorque", "P", "D" }, BodyVelocity = { "Velocity", "MaxForce", "P" },
	BodyAngularVelocity = { "AngularVelocity", "MaxTorque", "P" }, BodyForce = { "Force" },
	SpecialMesh = { "MeshType", "MeshId", "TextureId", "Scale", "Offset", "VertexColor" },
	BlockMesh = { "Scale", "Offset", "VertexColor" }, CylinderMesh = { "Scale", "Offset", "VertexColor" },
	Decal = { "Texture", "Color3", "Transparency", "Face", "ZIndex" },
	Texture = { "Texture", "Color3", "Transparency", "Face", "ZIndex", "StudsPerTileU", "StudsPerTileV", "OffsetStudsU", "OffsetStudsV" },
	Attachment = { "CFrame", "Visible" },
	ParticleEmitter = EPROPS, Beam = BPROPS, Trail = TPROPS,
	PointLight = { "Brightness", "Color", "Range", "Shadows", "Enabled" },
	SpotLight = { "Brightness", "Color", "Range", "Shadows", "Enabled", "Angle", "Face" },
	SurfaceLight = { "Brightness", "Color", "Range", "Shadows", "Enabled", "Angle", "Face" },
	Highlight = { "FillColor", "OutlineColor", "FillTransparency", "OutlineTransparency", "DepthMode", "Enabled", "Adornee" },
	Fire = { "Color", "SecondaryColor", "Heat", "Size", "Enabled", "TimeScale" },
	Smoke = { "Color", "Opacity", "RiseVelocity", "Size", "Enabled", "TimeScale" },
	Sparkles = { "SparkleColor", "Enabled", "TimeScale" },
	-- (3.30: textures of PBR parts (read with gethiddenproperty when the plain read is refused), screen effects, sky)
	SurfaceAppearance = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap", "AlphaMode", "Color", "ColorMapContent", "NormalMapContent", "RoughnessMapContent", "MetalnessMapContent" },
	ColorCorrectionEffect = { "Brightness", "Contrast", "Saturation", "TintColor", "Enabled" }, BlurEffect = { "Size", "Enabled" },
	BloomEffect = { "Intensity", "Size", "Threshold", "Enabled" }, SunRaysEffect = { "Intensity", "Spread", "Enabled" },
	DepthOfFieldEffect = { "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity", "Enabled" },
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "SunTextureId", "MoonTextureId", "SunAngularSize", "MoonAngularSize", "StarCount", "CelestialBodiesShown" },
	Clouds = { "Cover", "Density", "Color", "Enabled" },
	Animation = { "AnimationId" }, ValueBase = { "Value" },
	Weld = { "C0", "C1", "Part0", "Part1" }, Motor6D = { "C0", "C1", "Part0", "Part1" }, WeldConstraint = { "Part0", "Part1" },
	Sound = { "SoundId", "Volume", "PlaybackSpeed", "Looped", "RollOffMode", "RollOffMinDistance", "RollOffMaxDistance", "TimePosition", "PlayOnRemove", "SoundGroup",
		"PlaybackRegionsEnabled", "PlaybackRegion", "LoopRegion" },
	BillboardGui = { "Size", "StudsOffset", "StudsOffsetWorldSpace", "AlwaysOnTop", "LightInfluence", "MaxDistance", "Brightness", "Adornee", "ExtentsOffset",
		"ExtentsOffsetWorldSpace", "SizeOffset", "ClipsDescendants", "ZIndexBehavior", "DistanceLowerLimit", "DistanceUpperLimit", "DistanceStep" },
	-- (3.17: every UI class, so a popup's builder rebuilds it)
	GuiObject = { "Size", "Position", "AnchorPoint", "Rotation", "BackgroundColor3", "BackgroundTransparency", "BorderSizePixel", "BorderColor3", "Visible",
		"ZIndex", "LayoutOrder", "ClipsDescendants", "AutomaticSize", "SizeConstraint", "Selectable", "Active" },
	ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "SliceScale", "ImageRectOffset", "ImageRectSize", "ResampleMode", "TileSize" },
	ImageButton = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter", "SliceScale", "ImageRectOffset", "ImageRectSize", "ResampleMode", "TileSize",
		"HoverImage", "PressedImage", "AutoButtonColor" },
	TextLabel = { "Text", "TextColor3", "TextTransparency", "TextSize", "FontFace", "TextScaled", "TextWrapped", "RichText", "TextStrokeColor3", "TextStrokeTransparency",
		"TextXAlignment", "TextYAlignment", "LineHeight", "MaxVisibleGraphemes", "TextTruncate" },
	TextButton = { "Text", "TextColor3", "TextTransparency", "TextSize", "FontFace", "TextScaled", "TextWrapped", "RichText", "TextStrokeColor3", "TextStrokeTransparency",
		"TextXAlignment", "TextYAlignment", "LineHeight", "MaxVisibleGraphemes", "AutoButtonColor" },
	TextBox = { "Text", "PlaceholderText", "TextColor3", "TextTransparency", "TextSize", "FontFace", "TextScaled", "TextWrapped" },
	ScrollingFrame = { "CanvasSize", "CanvasPosition", "ScrollBarThickness", "ScrollBarImageColor3", "ScrollingDirection", "AutomaticCanvasSize", "ElasticBehavior" },
	CanvasGroup = { "GroupColor3", "GroupTransparency" },
	ViewportFrame = { "Ambient", "LightColor", "LightDirection", "ImageColor3", "ImageTransparency", "CurrentCamera" },
	Camera = { "CFrame", "FieldOfView", "Focus" },
	LayerCollector = { "Enabled", "ResetOnSpawn", "ZIndexBehavior" },
	ScreenGui = { "DisplayOrder", "IgnoreGuiInset", "ScreenInsets" },
	SurfaceGui = { "Face", "CanvasSize", "PixelsPerStud", "SizingMode", "AlwaysOnTop", "LightInfluence", "Brightness" },
	UIGradient = { "Color", "Transparency", "Rotation", "Offset", "Enabled" },
	UIStroke = { "Color", "Thickness", "Transparency", "ApplyStrokeMode", "LineJoinMode", "Enabled" },
	UICorner = { "CornerRadius" },
	UIScale = { "Scale" },
	UIPadding = { "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom" },
	UIAspectRatioConstraint = { "AspectRatio", "AspectType", "DominantAxis" },
	UISizeConstraint = { "MinSize", "MaxSize" },
	UITextSizeConstraint = { "MinTextSize", "MaxTextSize" },
	UIListLayout = { "FillDirection", "Padding", "HorizontalAlignment", "VerticalAlignment", "SortOrder", "Wraps" },
	UIGridLayout = { "CellSize", "CellPadding", "FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder", "StartCorner" },
	UIPageLayout = { "Animated", "Circular", "EasingDirection", "EasingStyle", "TweenTime", "Padding" },
	UIFlexItem = { "FlexMode", "GrowRatio", "ShrinkRatio" },
	Animation = { "AnimationId" },
}
local TREESKIP = { Script = true, LocalScript = true, ModuleScript = true, Animator = true, HumanoidDescription = true }
X.HIDDEN = { ColorMap = true, NormalMap = true, RoughnessMap = true, MetalnessMap = true, MeshId = true, TextureID = true, InitialSize = true, MeshSize = true }
function X.snap(root, budget)
	budget = budget or { n = 0 }
	local rootCF = (root:IsA("BasePart") and root.CFrame) or (root:IsA("Model") and sf(function() return root:GetPivot() end)) or nil
	local function path(i)
		if not i then return nil end
		if i == root then return "." end
		if i:IsDescendantOf(root) then
			local o, n = {}, i
			while n and n ~= root do
				-- (3.41) one of several siblings with this name: which one, "Name#~k" (k-th of them in child order)
				local seg = n.Name
				local par = n.Parent
				if par then
					local k, c = 0, 0
					for _, sib in ipairs(par:GetChildren()) do
						if sib.Name == seg then
							c = c + 1
							if sib == n then k = c end
						end
					end
					if c > 1 then seg = seg .. "#~" .. k end
				end
				table.insert(o, 1, seg)
				n = n.Parent
			end
			return table.concat(o, ".")
		end
		return "<outside> " .. sp(i, 3)
	end
	local function one(i, depth)
		if budget.n >= C.TreeNodes or TREESKIP[i.ClassName] then return nil end
		budget.n = budget.n + 1
		local node = { c = i.ClassName, n = i.Name, p = {}, k = {} }
		local seen = {}
		for cls, list in pairs(TREEPROPS) do
			if i:IsA(cls) then
				for _, k in pairs(list) do
					if not seen[k] then
						seen[k] = true
						local v = gp(i, k)
						if v == nil and X.HIDDEN[k] and typeof(gethiddenproperty) == "function" then
							local okH, hv = pcall(gethiddenproperty, i, k)
							if okH then v = hv end
						end
						if typeof(v) == "Content" then
							local okU, u = pcall(function() return v.Uri end)
							if not okU or u == nil or u == "" then v = nil end
						end
						if v ~= nil then
							if typeof(v) == "Instance" then
								node.p[k] = { ref = path(v) }
							elseif (k == "CFrame" and i:IsA("BasePart") or k == "WorldPivot") and rootCF and typeof(v) == "CFrame" then
								node.p[k] = rootCF:ToObjectSpace(v)
							else
								node.p[k] = v
							end
						end
					end
				end
			end
		end
		local at = i:GetAttributes()
		if next(at) then node.a = at end
		if depth < 16 then
			for _, c in pairs(i:GetChildren()) do
				local k2 = one(c, depth + 1)
				if k2 then node.k[#node.k + 1] = k2 end
			end
		end
		return node
	end
	return one(root, 0)
end
-- a value as Luau source
function X.lit(v)
	local t = typeof(v)
	if t == "number" then return fn(v, 4)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "Vector3" then return "Vector3.new(" .. fn(v.X, 4) .. ", " .. fn(v.Y, 4) .. ", " .. fn(v.Z, 4) .. ")"
	elseif t == "Vector2" then return "Vector2.new(" .. fn(v.X, 4) .. ", " .. fn(v.Y, 4) .. ")"
	elseif t == "CFrame" then
		local c = { v:GetComponents() }
		for x = 1, 12 do c[x] = fn(c[x], 5) end
		return "CFrame.new(" .. table.concat(c, ", ") .. ")"
	elseif t == "Color3" then return string.format("Color3.fromRGB(%d, %d, %d)", math.round(v.R * 255), math.round(v.G * 255), math.round(v.B * 255))
	elseif t == "NumberRange" then return "NumberRange.new(" .. fn(v.Min, 4) .. ", " .. fn(v.Max, 4) .. ")"
	elseif t == "NumberSequence" then
		local o = {}
		for _, k in pairs(v.Keypoints) do o[#o + 1] = "NumberSequenceKeypoint.new(" .. fn(k.Time, 4) .. ", " .. fn(k.Value, 4) .. ", " .. fn(k.Envelope, 4) .. ")" end
		return "NS({ " .. table.concat(o, ", ") .. " })"
	elseif t == "ColorSequence" then
		local o = {}
		for _, k in pairs(v.Keypoints) do
			o[#o + 1] = string.format("ColorSequenceKeypoint.new(%s, Color3.fromRGB(%d, %d, %d))", fn(k.Time, 4), math.round(k.Value.R * 255), math.round(k.Value.G * 255), math.round(k.Value.B * 255))
		end
		return "CS({ " .. table.concat(o, ", ") .. " })"
	elseif t == "EnumItem" then return tostring(v)
	elseif t == "UDim2" then return string.format("UDim2.new(%s, %s, %s, %s)", fn(v.X.Scale, 4), fn(v.X.Offset), fn(v.Y.Scale, 4), fn(v.Y.Offset))
	elseif t == "UDim" then return string.format("UDim.new(%s, %s)", fn(v.Scale, 4), fn(v.Offset))
	elseif t == "table" and v.ref then return "REF(" .. string.format("%q", v.ref) .. ")"
	elseif t == "Rect" then return string.format("Rect.new(%s, %s, %s, %s)", fn(v.Min.X, 3), fn(v.Min.Y, 3), fn(v.Max.X, 3), fn(v.Max.Y, 3))
	elseif t == "Font" then
		-- (3.32: a font with a weight outside Enum.FontWeight (Nightbound's UI has them) throws "Invalid value for enum
		-- FontWeight" on reading .Weight - it stopped every save that had UI in it)
		local okF, fam = pcall(function() return v.Family end)
		local okW, w = pcall(function() return v.Weight.Name end)
		local okS, st = pcall(function() return v.Style.Name end)
		local okB, bold = pcall(function() return v.Bold end)
		if not okW then w = (okB and bold) and "Bold" or "Regular" end
		return string.format("Font.new(%q, Enum.FontWeight.%s, Enum.FontStyle.%s)", okF and fam or "rbxasset://fonts/families/SourceSansPro.json", w, okS and st or "Normal")
	elseif t == "Content" then
		local ok, u = pcall(function() return v.Uri end)
		return string.format("%q", ok and u or tostring(v))
	elseif t == "BrickColor" then return "BrickColor.new(" .. string.format("%q", v.Name) .. ")"
	end
	return nil
end
function X.treeLua(node, ind)
	ind = ind or ""
	local ps = {}
	local keys = {}
	for k in pairs(node.p) do keys[#keys + 1] = k end
	table.sort(keys)
	for _, k in pairs(keys) do
		local s2 = X.lit(node.p[k])
		if s2 then ps[#ps + 1] = k .. " = " .. s2 end
	end
	local at = {}
	for k, v in pairs(node.a or {}) do
		local s2 = X.lit(v)
		if s2 then at[#at + 1] = string.format("[%q] = %s", k, s2) end
	end
	local o = ind .. string.format("N(%q, %q, { %s }, { %s }", node.c, node.n, table.concat(ps, ", "), table.concat(at, ", "))
	if #node.k > 0 then
		local kids = {}
		for _, c in pairs(node.k) do kids[#kids + 1] = X.treeLua(c, ind .. "\t") end
		o = o .. ", {\n" .. table.concat(kids, ",\n") .. "\n" .. ind .. "})"
	else
		o = o .. ")"
	end
	return o
end
X.TREEHEADER = [==[
	-- paste-ready builders: Builders["name"]() returns a fresh copy (parts' CFrames are relative to the first part).
	-- (MeshPart MeshIds can't be set from a script: make those parts with AssetService:CreateMeshPartAsync(MeshId).)
	-- local function NS(k) return NumberSequence.new(k) end
	-- local function CS(k) return ColorSequence.new(k) end
	-- local function REF(path) return path end -- (Part0 / Attachment0 etc.: hook them up after building; "Name#~2" = the 2nd child of that name)
	-- local function N(class, name, props, attrs, kids)
	-- 	local i = Instance.new(class) i.Name = name
	-- 	for k, v in pairs(props) do if type(v) ~= "string" or k ~= "Part0" and k ~= "Part1" and k ~= "Attachment0" and k ~= "Attachment1" then pcall(function() i[k] = v end) end end
	-- 	for k, v in pairs(attrs) do i:SetAttribute(k, v) end
	-- 	for _, c in pairs(kids or {}) do c.Parent = i end
	-- 	return i
	-- end]==]

local function isAsset(k, v)
	if type(v) ~= "string" or v == "" or #v > 300 then return false end
	if string.find(k, "Texture") or string.find(k, "MeshId") or string.find(k, "SoundId") or string.find(k, "Image")
		or string.find(k, "Map") or string.find(k, "Mesh") then return true end
	return aid(v) ~= nil and (string.find(v, "rbxasset", 1, true) ~= nil or string.find(v, "http", 1, true) ~= nil)
end

local function put(d, k, v, t)
	if t == "EnumItem" then
		local et, ev = string.match(tostring(v), "^Enum%.([%w_]+)%.([%w_]+)$")
		d[k] = { kind = "enum", enumType = et, value = ev }
	elseif t == "ColorSequence" then
		d[k] = seqD(v)
		for _, kp in pairs(d[k].keypoints) do d.colors[#d.colors + 1] = { property = k, hex = kp.color, rgb = kp.rgb } end
	elseif t == "NumberSequence" or t == "NumberRange" then
		d[k] = seqD(v)
	elseif t == "Color3" then
		d[k] = { kind = "color3", hex = hex(v), rgb = rgb(v) }
		d.colors[#d.colors + 1] = { property = k, hex = hex(v), rgb = rgb(v) }
	elseif t == "BrickColor" then
		d[k] = v.Name
	elseif t == "Vector3" then
		d[k] = { rd(v.X, 3), rd(v.Y, 3), rd(v.Z, 3) }
	elseif t == "Vector2" then
		d[k] = { rd(v.X, 3), rd(v.Y, 3) }
	elseif t == "CFrame" then
		local l = l2(v)
		d[k] = { pos = { rd(v.X, 3), rd(v.Y, 3), rd(v.Z, 3) }, rel = l and { rd(l.Position.X, 3), rd(l.Position.Y, 3), rd(l.Position.Z, 3) } }
	elseif t == "number" then
		d[k] = rd(v, 4)
	elseif t == "boolean" then
		d[k] = v
	elseif t == "string" then
		d[k] = v
		if isAsset(k, v) then d.assets[#d.assets + 1] = { property = k, raw = v, id = aid(v) } end
	elseif t == "Rect" then
		d[k] = { min = { rd(v.Min.X, 2), rd(v.Min.Y, 2) }, max = { rd(v.Max.X, 2), rd(v.Max.Y, 2) } }
	elseif t == "Instance" then
		local cf = v:IsA("Attachment") and gp(v, "WorldCFrame")
		local l = cf and l2(cf)
		d[k] = { path = sp(v, 4), class = v.ClassName, rel = l and { rd(l.Position.X, 2), rd(l.Position.Y, 2), rd(l.Position.Z, 2) } }
	end
end

X.propKeys = {}
local function dumpProps(i, list)
	local d = { assets = {}, colors = {} }
	local seen = {}
	local function take(k)
		if seen[k] or NOISE[k] then return end
		seen[k] = true
		local v, t = gp(i, k), nil
		if v == nil then return end
		t = typeof(v)
		if t == "function" or t == "table" or t == "thread" then return end
		put(d, k, v, t)
	end
	for _, p in pairs(list) do take(p) end
	-- (3.16: the executor's full property list, read once per class and kept sorted - not fetched + sorted per object)
	local ks = X.propKeys[i.ClassName]
	if ks == nil then
		ks = false
		local ok, all = pcall(function() return i:GetProperties() end)
		if ok and type(all) == "table" then
			ks = {}
			for k in pairs(all) do if type(k) == "string" then ks[#ks + 1] = k end end
			table.sort(ks)
		end
		X.propKeys[i.ClassName] = ks
	end
	if ks then for _, k in ipairs(ks) do take(k) end end
	return d
end

function dumpE(e)
	if not e then return nil end
	local d = dumpProps(e, e:IsA("Beam") and BPROPS or (e:IsA("Trail") and TPROPS or EPROPS))
	d.class, d.name = e.ClassName, e.Name
	local at = e:GetAttributes()
	if next(at) then d.attributes = at end
	local h = e.Parent
	if h then
		d.hostName, d.hostClass, d.hostPath = h.Name, h.ClassName, sp(h, 4)
		if h:IsA("BasePart") then
			d.hostSize = { rd(h.Size.X, 3), rd(h.Size.Y, 3), rd(h.Size.Z, 3) }
			d.hostMaterial, d.hostTransparency = h.Material.Name, rd(h.Transparency, 3)
			d.hostColor, d.hostColorRgb = hex(h.Color), rgb(h.Color)
			d.hostShape = h:IsA("Part") and h.Shape.Name or nil
			local l = l2(h.CFrame)
			if l then d.hostOffset = { rd(l.Position.X, 3), rd(l.Position.Y, 3), rd(l.Position.Z, 3) } end
			local tx = h:IsA("MeshPart") and gp(h, "TextureID") or gp(h, "Texture")
			if type(tx) == "string" and tx ~= "" then
				d.hostTexture = { raw = tx, id = aid(tx) }
				d.assets[#d.assets + 1] = { property = "HostTexture", raw = tx, id = aid(tx) }
			end
			local mi = h:IsA("MeshPart") and gp(h, "MeshId") or nil
			if type(mi) == "string" and mi ~= "" then
				d.hostMeshId = { raw = mi, id = aid(mi) }
				d.assets[#d.assets + 1] = { property = "HostMeshId", raw = mi, id = aid(mi) }
			end
			d.colors[#d.colors + 1] = { property = "HostColor", hex = hex(h.Color), rgb = rgb(h.Color) }
		elseif h:IsA("Attachment") then
			local wc = gp(h, "WorldCFrame")
			local l = wc and l2(wc)
			if l then d.hostOffset = { rd(l.Position.X, 3), rd(l.Position.Y, 3), rd(l.Position.Z, 3) } end
			d.hostParent = h.Parent and h.Parent.Name
			if h.Parent and h.Parent:IsA("BasePart") then
				d.hostSize = { rd(h.Parent.Size.X, 3), rd(h.Parent.Size.Y, 3), rd(h.Parent.Size.Z, 3) }
			end
		end
	end
	return d
end

function dumpMesh(i)
	local d = dumpProps(i, MPROPS)
	d.class, d.name = i.ClassName, i.Name
	if i:IsA("BasePart") then
		d.size = { rd(i.Size.X, 3), rd(i.Size.Y, 3), rd(i.Size.Z, 3) }
		d.colorHex, d.colorRgb = hex(i.Color), rgb(i.Color)
	end
	return d
end

function dumpSnd(s)
	local d = dumpProps(s, SPROPS)
	d.class, d.name = s.ClassName, s.Name
	d.parent = s.Parent and sp(s.Parent, 4) or nil
	return d
end

local function mText(x)
	local id = x.MeshId and aid(x.MeshId)
	local tx = (x.TextureId and aid(x.TextureId)) or (x.TextureID and aid(x.TextureID)) or (x.Texture and aid(x.Texture))
	local mt = type(x.MeshType) == "table" and x.MeshType.value or nil
	local o = (id and ("mesh " .. id)) or (mt and mt ~= "FileMesh" and mt) or x.class or "?"
	if tx then o = o .. " tex " .. tx end
	if type(x.Scale) == "table" then o = o .. " scale (" .. fn(x.Scale[1], 3) .. ", " .. fn(x.Scale[2], 3) .. ", " .. fn(x.Scale[3], 3) .. ")" end
	if type(x.Offset) == "table" and (x.Offset[1] ~= 0 or x.Offset[2] ~= 0 or x.Offset[3] ~= 0) then o = o .. " offset (" .. fn(x.Offset[1], 3) .. ", " .. fn(x.Offset[2], 3) .. ", " .. fn(x.Offset[3], 3) .. ")" end
	if type(x.VertexColor) == "table" and (x.VertexColor[1] ~= 1 or x.VertexColor[2] ~= 1 or x.VertexColor[3] ~= 1) then o = o .. " vcolor (" .. fn(x.VertexColor[1], 3) .. ", " .. fn(x.VertexColor[2], 3) .. ", " .. fn(x.VertexColor[3], 3) .. ")" end
	if type(x.Transparency) == "number" and x.Transparency ~= 0 then o = o .. " transp " .. fn(x.Transparency, 3) end
	return o
end
local function mLua(x)
	local f = {}
	local function v3(k) local v = x[k] if type(v) == "table" and #v == 3 then f[#f + 1] = k .. " = Vector3.new(" .. fn(v[1], 4) .. ", " .. fn(v[2], 4) .. ", " .. fn(v[3], 4) .. ")" end end
	f[#f + 1] = "Class = " .. qs(x.class or "?")
	f[#f + 1] = "Name = " .. qs(x.name or "?")
	for _, k in { "MeshId", "TextureId", "TextureID", "Texture" } do if type(x[k]) == "string" and x[k] ~= "" then f[#f + 1] = k .. " = " .. qs(x[k]) end end
	if type(x.MeshType) == "table" and x.MeshType.value then f[#f + 1] = "MeshType = Enum.MeshType." .. x.MeshType.value end
	v3("Scale") v3("Offset") v3("VertexColor")
	if type(x.Transparency) == "number" then f[#f + 1] = "Transparency = " .. fn(x.Transparency, 4) end
	if type(x.Color3) == "table" and x.Color3.rgb then f[#f + 1] = string.format("Color3 = Color3.fromRGB(%d, %d, %d)", x.Color3.rgb[1], x.Color3.rgb[2], x.Color3.rgb[3]) end
	if type(x.Face) == "table" and x.Face.value then f[#f + 1] = "Face = Enum.NormalId." .. x.Face.value end
	return "{ " .. table.concat(f, ", ") .. " }"
end

X.hbName = {}
X.hbNames = 0
function isHB(n)
	-- (3.16: names repeat endlessly - each is checked once)
	local r = X.hbName[n]
	if r ~= nil then return r end
	local s = string.lower(tostring(n))
	r = false
	for _, p in pairs(HBNAMES) do if string.find(s, p, 1, true) then r = true break end end
	if X.hbNames < 20000 then
		X.hbNames = X.hbNames + 1
		X.hbName[n] = r
	end
	return r
end

local function hasVis(i)
	if VIS[i.ClassName] or i:IsA("Decal") or i:IsA("Texture") then return true end
	for _, d in pairs(i:GetDescendants()) do
		if VIS[d.ClassName] or d:IsA("Decal") or d:IsA("Texture") or d:IsA("SpecialMesh") then return true end
		if d:IsA("BasePart") and d.Transparency < 0.98 then return true end
	end
	return i:IsA("BasePart") and i.Transparency < 0.98
end

local function hbKind(i)
	if not i:IsA("BasePart") then return nil end
	if isHB(i.Name) then return "named" end
	if i.Transparency >= 0.98 and not i.CanCollide and i.Size.Magnitude > 2.5 and not hasVis(i) then return "invisible" end
end

function describe(i)
	local d = { name = i.Name, class = i.ClassName, path = sp(i.Parent, 3), folder = i.Parent and i.Parent.Name, assets = {}, colors = {} }
	if i:IsA("BasePart") then
		d.size, d.material, d.transparency, d.color = i.Size, i.Material.Name, rd(i.Transparency, 3), hex(i.Color)
		d.colorRgb = rgb(i.Color)
		d.anchored, d.canCollide, d.canTouch, d.canQuery, d.massless = i.Anchored, i.CanCollide, i.CanTouch, i.CanQuery, i.Massless
		d.shape = i:IsA("Part") and i.Shape.Name or nil
		local av = gp(i, "AssemblyLinearVelocity") or Vector3.zero
		d.velocity, d.localVelocity = av, ldir(av)
		d.colors[#d.colors + 1] = { property = "Color", hex = hex(i.Color), rgb = rgb(i.Color) }
		local tx = i:IsA("MeshPart") and gp(i, "TextureID") or gp(i, "Texture")
		if type(tx) == "string" and tx ~= "" then
			d.hostTexture = tx
			d.assets[#d.assets + 1] = { property = "HostTexture", raw = tx, id = aid(tx) }
		end
		local mi = i:IsA("MeshPart") and gp(i, "MeshId") or nil
		if type(mi) == "string" and mi ~= "" then
			d.hostMeshId = mi
			d.assets[#d.assets + 1] = { property = "HostMeshId", raw = mi, id = aid(mi) }
		end
	elseif i:IsA("Model") then
		d.size = sf(function() return i:GetExtentsSize() end)
	end
	local at = i:GetAttributes()
	if next(at) then d.attributes = at end
	local cf = cfOf(i)
	if cf then
		local l = l2(cf)
		if l then d.offset, d.offsetCF = l.Position, l end
		d.world = cf
		if Rec.startCF then d.startOffset = Rec.startCF:ToObjectSpace(cf).Position end
		-- (3.2: a world effect also measured from the camera - some sit in front of it)
		local cam = X.bornT and X.camAt(X.bornT)
		if cam then d.camCF = cam:ToObjectSpace(cf) end
	end
	d.emitters, d.beams, d.trails, d.meshes, d.sounds, d.contents = {}, {}, {}, {}, {}, {}
	local function scan(n)
		d.contents[n.ClassName] = (d.contents[n.ClassName] or 0) + 1
		if n:IsA("ParticleEmitter") then d.emitters[#d.emitters + 1] = dumpE(n)
		elseif n:IsA("Beam") then d.beams[#d.beams + 1] = dumpE(n)
		elseif n:IsA("Trail") then d.trails[#d.trails + 1] = dumpE(n)
		elseif n:IsA("SpecialMesh") or n:IsA("MeshPart") or n:IsA("SurfaceAppearance") or n:IsA("Decal") or n:IsA("Texture") then
			d.meshes[#d.meshes + 1] = dumpMesh(n)
		elseif n:IsA("Sound") then d.sounds[#d.sounds + 1] = dumpSnd(n)
		end
	end
	scan(i)
	local desc = i:GetDescendants()
	for _, n in ipairs(desc) do scan(n) end
	for _, grp in { d.emitters, d.beams, d.trails, d.meshes, d.sounds } do
		for _, e in pairs(grp) do
			for _, a in pairs(e.assets or {}) do d.assets[#d.assets + 1] = a end
			for _, c in pairs(e.colors or {}) do d.colors[#d.colors + 1] = c end
		end
	end
	for _, w in ipairs(desc) do
		if w:IsA("WeldConstraint") or w:IsA("Weld") or w:IsA("Motor6D") then
			local o = (w.Part0 and not w.Part0:IsDescendantOf(i)) and w.Part0 or ((w.Part1 and not w.Part1:IsDescendantOf(i)) and w.Part1 or nil)
			if o then
				local c = chOf(o)
				d.weldedTo = (c and (wname(c) .. ".") or "") .. o.Name
				break
			end
		end
	end
	return d
end

function eText(e)
	local o = {}
	if e.attributes then
		for _, k in { "EmitCount", "EmitDelay", "EmitDuration" } do
			if e.attributes[k] ~= nil then o[#o + 1] = k .. " " .. tostring(e.attributes[k]) end
		end
	end
	if e.Texture then
		local t = type(e.Texture) == "table" and e.Texture.raw or e.Texture
		if t and t ~= "" then o[#o + 1] = "tex " .. tostring(aid(t) or t) end
	end
	if e.Rate then o[#o + 1] = "rate " .. fn(e.Rate, 2) end
	if e.Lifetime then o[#o + 1] = "life " .. seqT(e.Lifetime) end
	if e.Speed then o[#o + 1] = "speed " .. seqT(e.Speed) end
	if e.Size then o[#o + 1] = "size " .. seqT(e.Size) end
	if e.Color then o[#o + 1] = "color " .. seqT(e.Color) end
	if e.SpreadAngle then o[#o + 1] = "spread " .. seqT(e.SpreadAngle) end
	if e.Shape then o[#o + 1] = "shape " .. seqT(e.Shape) end
	return table.concat(o, " ")
end

---------------------------------------------------------------------------------------------------
local tracked = setmetatable({}, { __mode = "k" })
TRACKED = tracked
-- (you and everyone in scope: a victim's reaction animation is usually already going when a hit phase starts)
local function snapAll()
	snapTracks(me())
	for m in pairs(tracked) do
		if m ~= me() and m.Parent and inScope(m) then snapTracks(m) end
	end
end

local function moverInfo(m, who)
	local d, txt = { class = m.ClassName, name = m.Name }, m.ClassName
	if m:IsA("BodyVelocity") then
		local l = ldir(m.Velocity)
		d.localVelocity, d.maxForce = l, m.MaxForce
		txt = "BodyVelocity " .. dw(l) .. " (|v| " .. fn(m.Velocity.Magnitude, 1) .. ")"
	elseif m:IsA("LinearVelocity") then
		local v = m.VectorVelocity
		if m.RelativeTo == Enum.ActuatorRelativeTo.World then v = ldir(v) end
		d.localVelocity, d.relativeTo, d.mode = v, m.RelativeTo.Name, m.VelocityConstraintMode.Name
		txt = "LinearVelocity " .. dw(v) .. " (" .. m.RelativeTo.Name .. ", " .. m.VelocityConstraintMode.Name .. ")"
	elseif m:IsA("BodyPosition") or m:IsA("AlignPosition") then
		local l = l2(CFrame.new(m.Position))
		d.localPosition = l and l.Position
		txt = m.ClassName .. " → " .. (l and dw(l.Position) or v3s(m.Position))
	elseif m:IsA("BodyGyro") or m:IsA("AlignOrientation") then
		txt = m.ClassName
	elseif m:IsA("VectorForce") or m:IsA("BodyForce") then
		d.localForce = ldir(m.Force)
		txt = m.ClassName .. " " .. dw(d.localForce)
	end
	return txt, d
end

-- a weld / constraint that joins two different characters: a grab. Logs where it holds them relative to you.
X.WELDS = { Weld = true, WeldConstraint = true, Motor6D = true, ManualWeld = true, ManualGlue = true, Snap = true, RigidConstraint = true,
	AlignPosition = true, AlignOrientation = true, BallSocketConstraint = true, RopeConstraint = true, RodConstraint = true, HingeConstraint = true }
function X.ends(i)
	local a = gp(i, "Part0") or (gp(i, "Attachment0") and gp(i, "Attachment0").Parent)
	local b = gp(i, "Part1") or (gp(i, "Attachment1") and gp(i, "Attachment1").Parent)
	return a, b
end
function X.weld(i)
	if not i.Parent or Rec.state == "idle" then return end
	local a, b = X.ends(i)
	if not (a and b) then
		-- (Part0 / Part1 often get set right after the weld is made)
		X.retried = X.retried or setmetatable({}, { __mode = "k" })
		if not X.retried[i] then
			X.retried[i] = true
			task.delay(0.05, g(X.weld), i)
		end
		return
	end
	local ca, cb = chOf(a), chOf(b)
	if not ca or not cb or ca == cb then return end
	if not (inScope(ca) or inScope(cb)) then return end
	local mine2 = isMe(ca) and ca or (isMe(cb) and cb) or nil
	local other = (mine2 == ca) and cb or ca
	if mine2 then markV(other, "grabbed") end
	local r = myRoot()
	local orr = rootOf(other)
	local rel = (r and orr) and r.CFrame:ToObjectSpace(orr.CFrame) or nil
	local d = { kind = "weld", class = i.ClassName, part0 = sp(a, 3), part1 = sp(b, 3), c0 = gp(i, "C0"), c1 = gp(i, "C1"), holder = mine2 and "YOU" or ca.Name,
		held = other.Name, rel = rel }
	local txt = "🔗 " .. i.ClassName .. " joins " .. d.part0 .. " ↔ " .. d.part1
	if rel then
		local _, yw = rel:ToOrientation()
		txt = txt .. " - holds " .. other.Name .. " at " .. dw(rel.Position) .. " from you, facing " .. fn(math.deg(yw), 0) .. "°"
	end
	local ev = log("MOVE", other, txt, d)
	local t0 = now()
	i.Destroying:Once(g(function()
		if Rec.state == "idle" then return end
		log("MOVE", other, "⛓ " .. i.ClassName .. " released after " .. fn(now() - t0, 3) .. "s", { kind = "weldEnd", class = i.ClassName, held = other.Name, after = rd(now() - t0, 3) })
	end))
	return ev
end
-- spans where a victim stayed at one spot relative to you (held / carried / pinned), from their track
function X.holds(tr)
	local o = {}
	local cur = nil
	local function close()
		if cur and cur.last.t - cur.first.t >= 0.25 then
			local moved = (cur.last.wp - cur.first.wp).Magnitude
			o[#o + 1] = { from = cur.first.t, to = cur.last.t, rel = cur.first.rel, yaw = cur.first.yaw, dist = cur.first.dist, carried = rd(moved, 2) }
		end
		cur = nil
	end
	for _, p in pairs(tr) do
		if p.rel and p.wp then
			if cur and (p.rel - cur.first.rel).Magnitude <= 0.2 and math.abs(((p.yaw or 0) - (cur.first.yaw or 0) + 180) % 360 - 180) <= 6 then
				cur.last = p
			else
				close()
				cur = { first = p, last = p }
			end
		end
	end
	close()
	return o
end
local function logMover(m, who)
	if not m.Parent then return end
	if who and who ~= me() then markV(who, "mover") end
	local txt, d = moverInfo(m, who)
	local ev = log("MOVE", who, "+ " .. txt, d)
	if not ev then return end
	local t0 = now()
	local conn
	conn = m.AncestryChanged:Connect(function(_, p)
		if p == nil then
			conn:Disconnect()
			d.duration = rd(now() - t0, 3)
			log("MOVE", who, "- " .. m.ClassName .. " removed after " .. fn(d.duration, 3) .. "s", { class = m.ClassName, kind = "end", duration = d.duration })
		end
	end)
end

local function logToggle(i, who)
	if not (i:IsA("ParticleEmitter") or i:IsA("Beam") or i:IsA("Trail") or i:IsA("Highlight")) then return end
	local info = tracked[who]
	if not info then return end
	info.conns[#info.conns + 1] = i:GetPropertyChangedSignal("Enabled"):Connect(g(function()
		if Rec.state == "idle" or not inScope(who) then return end
		log("VFX", who, (i.Enabled and "◉ enabled " or "○ disabled ") .. i.ClassName .. " '" .. i.Name .. "' on " .. sp(i.Parent, 2),
			{ class = i.ClassName, name = i.Name, enabled = i.Enabled, path = sp(i, 5), kind = "toggle", dump = dumpE(i) })
	end))
end

function trackChar(m)
	if tracked[m] or not m:IsA("Model") then return end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h then return end
	local info = { conns = {}, attrs = m:GetAttributes(), hattrs = h:GetAttributes(), tags = {}, hp = h.Health, kids = {} }
	for _, t in pairs(m:GetTags()) do info.tags[t] = true end
	tracked[m] = info
	local cons = info.conns
	local function add(c) cons[#cons + 1] = c end
	-- (3.11: every Animator in the character - some games animate through an AnimationController or a rig inside the
	-- character, not the Humanoid's Animator - and, every 0.1s, any track playing there that wasn't announced)
	info.animators = {}
	local function anim(an)
		for _, x in pairs(info.animators) do if x == an then return end end
		table.insert(info.animators, an)
		add(an.AnimationPlayed:Connect(g(function(tr) onAnim(m, tr) end)))
	end
	for _, x in pairs(m:GetDescendants()) do if x:IsA("Animator") then anim(x) end end
	add(m.DescendantAdded:Connect(g(function(c) if c:IsA("Animator") then anim(c) end end)))
	-- (3.16: any track playing that wasn't announced is picked up by one shared poll (X.pollAnims) - not a thread per character)

	add(h.HealthChanged:Connect(g(function(hp)
		local last = info.hp
		info.hp = hp
		if Rec.state == "idle" then return end
		local diff = last - hp
		if math.abs(diff) < 0.01 then return end
		if m == me() then
			log("HIT", m, (diff > 0 and "took " or "healed ") .. fn(math.abs(diff), 1) .. " HP (now " .. fn(hp, 1) .. ")", { amount = rd(-diff, 2), health = rd(hp, 2), target = "YOU" })
			return
		end
		if diff > 0 then markV(m, "damage") end
		local r, mr = rootOf(m), myRoot()
		if not r or not mr or not inR(r.Position) then return end
		local rel = mr.CFrame:ToObjectSpace(r.CFrame)
		log("HIT", m, (diff > 0 and "−" or "+") .. fn(math.abs(diff), 1) .. " HP → " .. m.Name .. " (at you " .. dw(rel.Position) .. ", " .. fn(rel.Position.Magnitude, 1) .. " studs)",
			{ amount = rd(diff, 2), health = rd(hp, 2), target = m.Name, offset = rel.Position, offsetCF = rel,
				distance = rd(rel.Position.Magnitude, 2), size = m:GetExtentsSize(), localVelocity = ldir(r.AssemblyLinearVelocity) })
	end)))

	add(h.StateChanged:Connect(g(function(o, n)
		if Rec.state == "idle" or not inScope(m) then return end
		if n == Enum.HumanoidStateType.Running or n == Enum.HumanoidStateType.RunningNoPhysics or n == Enum.HumanoidStateType.Landed then return end
		log("STATE", m, "state " .. o.Name .. " → " .. n.Name, { kind = "humanoidState", from = o.Name, to = n.Name })
	end)))

	for _, p in { "WalkSpeed", "JumpPower", "JumpHeight", "AutoRotate", "PlatformStand", "Sit", "FloorMaterial" } do
		local last = gp(h, p)
		add(h:GetPropertyChangedSignal(p):Connect(g(function()
			local v = h[p]
			local was = last
			last = v
			if Rec.state == "idle" or not inScope(m) then return end
			log("STATE", m, p .. " " .. ser(was) .. " → " .. ser(v), { kind = "property", property = p, from = was, to = v })
		end)))
	end

	add(m.ChildAdded:Connect(g(function(c)
		if Rec.state == "idle" or not inScope(m) then return end
		if c:IsA("BasePart") or c:IsA("Humanoid") or c:IsA("Script") or c:IsA("LocalScript") then return end
		if VIS[c.ClassName] then return end
		if c:IsA("Model") and c:FindFirstChildWhichIsA("BasePart", true) then return end
		local at = c:GetAttributes()
		local val = c:IsA("ValueBase") and gp(c, "Value") or nil
		info.kids[c] = now()
		if m ~= me() and any(c.Name, { "stun", "ragdoll", "hit", "freeze", "slow" }) then markV(m, "marker") end
		log("STATE", m, "+ " .. c.ClassName .. " '" .. c.Name .. "'" .. (val ~= nil and (" = " .. ser(val)) or "") .. (next(at) and ("  " .. ser(at)) or ""),
			{ kind = "childAdded", class = c.ClassName, name = c.Name, value = val, attributes = at })
		local store = c:GetAttributes()
		add(c.AttributeChanged:Connect(g(function(n)
			local v = c:GetAttribute(n)
			local was = store[n]
			store[n] = v
			if Rec.state == "idle" or not inScope(m) then return end
			log("STATE", m, "child attr " .. c.Name .. "." .. n .. ": " .. ser(was) .. " → " .. ser(v), { kind = "childAttribute", child = c.Name, name = n, from = was, to = v })
		end)))
	end)))

	add(m.ChildRemoved:Connect(g(function(c)
		local b = info.kids[c]
		info.kids[c] = nil
		if Rec.state == "idle" or not b then return end
		log("STATE", m, "- " .. c.ClassName .. " '" .. c.Name .. "' removed after " .. fn(now() - b, 3) .. "s", { kind = "childRemoved", class = c.ClassName, name = c.Name })
	end)))

	local function attrH(i, store, lbl)
		add(i.AttributeChanged:Connect(g(function(n)
			local v = i:GetAttribute(n)
			local was = store[n]
			store[n] = v
			if Rec.state == "idle" or not inScope(m) then return end
			log("STATE", m, lbl .. "attr " .. n .. ": " .. ser(was) .. " → " .. ser(v), { kind = "attribute", on = lbl == "" and "Character" or "Humanoid", name = n, from = was, to = v })
		end)))
	end
	attrH(m, info.attrs, "")
	attrH(h, info.hattrs, "Humanoid.")

	add(m.DescendantAdded:Connect(g(function(d)
		if Rec.state == "idle" or not inScope(m) then return end
		if MOVERS[d.ClassName] then task.defer(g(logMover), d, m) end
		if VIS[d.ClassName] then logToggle(d, m) end
		if d:IsA("BasePart") and isHB(d.Name) then task.defer(g(hookHB), d, m) end
	end)))
	for _, d in pairs(m:GetDescendants()) do
		if VIS[d.ClassName] then logToggle(d, m) end
		if d:IsA("BasePart") and isHB(d.Name) then task.defer(g(hookHB), d, m) end
	end
	add(m.Destroying:Connect(function()
		for _, c in pairs(cons) do pcall(function() c:Disconnect() end) end
		tracked[m] = nil
	end))
end

---------------------------------------------------------------------------------------------------
local hsounds = setmetatable({}, { __mode = "k" })
local sIgnore = lst(C.SIgnore)
local function logSnd(s, fresh)
	if Rec.state == "idle" or mine(s) or any(s.Name, sIgnore) then return end
	local own = chOf(s)
	local p = posOf(s.Parent)
	if own then
		if not inScope(own) then return end
	elseif p and not inR(p) then
		return
	end
	local id = aid(s.SoundId) or s.SoundId
	local rel = p and l2(CFrame.new(p))
	local pk = X.sndPeak[s]
	local vol = s.Volume
	if pk then
		vol = math.max(vol, pk.v)
		pk.until_ = now() + 0.15 -- (a few frames more: the game may still be setting it)
	end
	local d = { id = id, name = s.Name, volume = rd(vol, 3), playedVolume = rd(s.Volume, 3), flat = (p == nil), setting = X.volSetting(), speed = rd(s.PlaybackSpeed, 3), timePosition = rd(s.TimePosition, 3),
		looped = s.Looped, parent = sp(s.Parent, 4), rollOffMode = s.RollOffMode.Name, rollOffMin = rd(s.RollOffMinDistance, 1),
		rollOffMax = rd(s.RollOffMaxDistance, 1), emitterSize = rd(s.EmitterSize, 2), length = rd(s.TimeLength, 3), offset = rel and rel.Position }
	-- (3.6: the QTE prompt's own sounds (Hero's QTEHandler) - kept apart: they're the prompt, not the move)
	if string.find(sp(s.Parent, 6), "QTE", 1, true) or s.Name == "QTEHit" or s.Name == "QTEMiss" then d.qte = true end
	local sev = log("SOUND", own, "♪ " .. s.Name .. " rbxassetid://" .. tostring(id) .. " (vol " .. fn(d.volume, 2) .. ", pitch " .. fn(d.speed, 2) .. ") on " .. d.parent, d)
	if not sev then return end
	-- (3.5) where in the audio it starts: a sound that just started (Played) at TimePosition > 0 was started
	-- that far in on purpose; one we only found already playing started earlier (lag) - moved back instead.
	-- The game may also seek it just after :Play(), or play only a region of it - both are caught below.
	local spd = s.PlaybackSpeed > 0.01 and s.PlaybackSpeed or 1
	if fresh then
		d.startAt = rd(s.TimePosition, 3)
	else
		if s.TimePosition > 0.01 and s.TimePosition < 2 then sev.t = sev.t - s.TimePosition / spd end
		d.startAt = 0
		d.foundPlaying = true
	end
	pcall(function()
		if s.PlaybackRegionsEnabled and s.PlaybackRegion.Min > (d.startAt or 0) then
			d.startAt = rd(s.PlaybackRegion.Min, 3)
			d.region = { rd(s.PlaybackRegion.Min, 3), rd(s.PlaybackRegion.Max, 3) }
		end
	end)
	do
		local tp0, c0 = s.TimePosition, now()
		local seeks = {}
		local last, lastT = tp0, c0
		local sc
		sc = s:GetPropertyChangedSignal("TimePosition"):Connect(function()
			local t = now()
			if t - c0 > 3 then sc:Disconnect() return end
			local expect = last + (t - lastT) * spd
			local tp = s.TimePosition
			if math.abs(tp - expect) > 0.08 then
				-- (a jump: set by the game, not just playing on)
				if t - c0 < 0.3 and fresh then d.startAt = rd(tp - (t - c0) * spd, 3) else if #seeks < 8 then seeks[#seeks + 1] = { rd(t - c0, 3), rd(tp, 3) } end end
				d.seeks = seeks
			end
			last, lastT = tp, t
		end)
		s.Destroying:Once(function() sc:Disconnect() end)
		-- (and a check a moment in, for games that set it without the change being seen)
		task.delay(0.12, function()
			if not s.Parent or not s.IsPlaying then return end
			local est = s.TimePosition - (now() - c0) * spd
			if fresh and est > (d.startAt or 0) + 0.06 then d.startAt = rd(est, 3) end
		end)
	end
	d.timePosition = d.startAt or d.timePosition
	local t0, done = now(), false
	local function fin()
		if done then return end
		done = true
		d.played = rd(now() - t0, 3)
	end
	s.Stopped:Once(fin); s.Ended:Once(fin); s.Destroying:Once(fin)
	if pk then task.delay(0.2, function() d.volume = rd(math.max(d.volume, pk.v), 3) end) end
end
-- (3.4) a sound's real volume: games often set it after the sound appears, then scale it by the player's own
-- volume setting as it plays - so the loudest it was set to before (and just after) it started is kept
X.sndPeak = setmetatable({}, { __mode = "k" })
function X.volSetting()
	local best = nil
	for _, o in { P.LocalPlayer, P.LocalPlayer and P.LocalPlayer.Character } do
		if o then
			for k, v in pairs(o:GetAttributes()) do
				if type(v) == "number" and string.find(string.lower(k), "vol") then best = best or { k, v } end
			end
		end
	end
	return best
end
function hookSnd(s)
	if hsounds[s] then return end
	hsounds[s] = true
	local pk = { v = s.Volume, until_ = math.huge }
	X.sndPeak[s] = pk
	local vc
	vc = s:GetPropertyChangedSignal("Volume"):Connect(function()
		if now() > pk.until_ then vc:Disconnect() return end
		if s.Volume > pk.v then pk.v = s.Volume end
	end)
	s.Destroying:Once(function() vc:Disconnect() end)
	s.Played:Connect(g(function()
		logSnd(s, true)
		if X.ui and X.ui.on then pcall(X.uiSound, s) end
	end))
	if s.Playing and Rec.state ~= "idle" then task.defer(g(logSnd), s, false) end
end

---------------------------------------------------------------------------------------------------
local pend, pFlush, logged, clones, sigs = {}, false, {}, 0, {}
local FXSET = setmetatable({}, { __mode = "k" })
X.FXSET = FXSET

local function saveClone(i, lbl)
	if not C.Clone or Rec.state ~= "recording" or not Rec.save then return nil end
	if clones > C.MaxClones then return nil end
	local a = i.Archivable
	i.Archivable = true
	local ok, c = pcall(i.Clone, i)
	i.Archivable = a
	if not ok or not c then return nil end
	clones = clones + 1
	c.Name = lbl
	for _, d in pairs(c:GetDescendants()) do if d:IsA("BaseScript") then d.Enabled = false end end
	if c:IsA("BasePart") then c.Anchored = true end
	pcall(function() c.Parent = Rec.save end)
	return c
end

local function process(i, born)
	if not i.Parent or mine(i) then return end
	local own, p = chOf(i), posOf(i)
	if X.rigFx[i] then own = nil end
	-- (3.6: one looked at again after a teleport is measured from where you landed)
	X.bornT = (not own) and (X.measureAt[i] or born) or nil
	X.measureAt[i] = nil
	if own then
		if not inScope(own) then return end
	elseif not p or not inR(p) then
		-- (3.6: out of range now - but you may be teleported there in a moment)
		if p and Rec.state == "recording" then X.farAdd(i, born) end
		return
	end
	if i:IsA("Attachment") and not hasVis(i) then return end
	if X.mapPlain(i) then return end
	if i:IsA("Folder") and #i:GetChildren() == 0 then return end
	local hb = hbKind(i)
	local d = describe(i)
	pcall(X.tag36, i, d, own, born)
	X.bornT = nil
	local cat, txt
	if hb then
		cat = "HITBOX"
		d.hitboxKind = hb
		txt = "▣ " .. (hb == "named" and "hitbox" or "possible hitbox") .. " '" .. i.Name .. "' size " .. (d.size and v3s(d.size) or "?") .. (d.offset and (" at you " .. dw(d.offset)) or "") .. (d.weldedTo and (" welded to " .. d.weldedTo) or "")
	else
		cat = "VFX"
		local o = {}
		for _, e in pairs(d.emitters) do o[#o + 1] = "'" .. e.name .. "'{" .. eText(e) .. "}" end
		for _, e in pairs(d.beams) do o[#o + 1] = "beam '" .. e.name .. "'{" .. eText(e) .. "}" end
		for _, e in pairs(d.trails) do o[#o + 1] = "trail '" .. e.name .. "'{" .. eText(e) .. "}" end
		local ms = {}
		for _, m in pairs(d.meshes) do ms[#ms + 1] = mText(m) end
		txt = "✦ " .. i.ClassName .. " '" .. i.Name .. "' in " .. d.path .. " host " .. (d.size and ("size " .. v3s(d.size)) or "?") ..
			(#o > 0 and ("  " .. table.concat(o, " ")) or "") .. (#ms > 0 and ("  meshes " .. table.concat(ms, ", ")) or "") .. (d.offset and ("  at you " .. dw(d.offset)) or "")
	end
	local ev = log(cat, own, txt, d)
	if not ev then return end
	ev.t = math.min(ev.t, born)
	if Rec.state == "recording" then
		local sig = i.Name .. "|" .. i.ClassName .. "|" .. tostring(d.folder)
		if not sigs[sig] or cat == "HITBOX" then
			sigs[sig] = true
			local lbl = string.format("%06.3f %s", math.max(0, born - Rec.t0), i.Name)
			if saveClone(i, lbl) then d.saved = lbl end
		else
			d.duplicate = true
		end
	end
	FXSET[i] = ev
	if cat == "VFX" then pcall(X.fxAnim, i, ev, born) end
	if cat == "VFX" and Rec.state == "recording" then pcall(X.watchLoops, i, d, born) end
	if cat == "VFX" and Rec.state == "recording" and not d.duplicate then pcall(X.watchChanges, i, d, born) end
	if Rec.state == "recording" and not d.duplicate then
		-- (the rebuildable tree is written a little later, a few per frame)
		local budget = Rec.treeBudget
		X.job(function()
			if i.Parent and budget then
				local ok, tree = pcall(X.snap, i, budget)
				if ok then d.tree = tree end
			end
		end)
	end
	if (C.Motion or cat == "HITBOX") and #logged < 250 then logged[#logged + 1] = { inst = i, ev = ev, born = born, samples = {} } end
	local conn
	conn = i.AncestryChanged:Connect(function(_, p2)
		if p2 == nil then
			conn:Disconnect()
			d.lifetime = rd(now() - born, 3)
		end
	end)
	if i:IsA("BasePart") and isHB(i.Name) then task.defer(g(hookHB), i, own) end
end

-- (spread over frames: at most ~4ms of work per frame, so logging a big effect can't freeze the game -
-- a freeze would push every time after it late. Each thing keeps the time it appeared, however late it's read.)
local function flush()
	pFlush = false
	local b = pend
	pend = {}
	for i, born in pairs(b) do
		local n, skip = i.Parent, false
		while n and n ~= workspace and n ~= game do
			if b[n] then skip = true break end
			n = n.Parent
		end
		if not skip then X.job(function() pcall(process, i, born) end) end
	end
	X.pump(C.JobMs / 1000)
end

local CAND = { BasePart = true, Model = true, Attachment = true, Folder = true }
local function onDesc(i)
	local cls = i.ClassName
	if cls == "Sound" then hookSnd(i) return end
	if cls == "Humanoid" then
		if i.Parent and i.Parent:IsA("Model") then
			task.defer(g(trackChar), i.Parent)
			-- (3.7: a rig the game brings in that isn't anyone's character - Hero's ANIMATEABLEBUILDING, the furniture -
			-- logged as an effect too, so it has a builder)
			local m = i.Parent
			if Rec.state == "recording" and not FXSET[m] and P:GetPlayerFromCharacter(m) == nil and not P:FindFirstChild(m.Name) and not isMe(m)
				and not (X.live and m.Parent == X.live) then -- (3.15: TSB's NPCs / dummies in workspace.Live are characters)
				X.rigFx[m] = true
				task.defer(g(function() if not FXSET[m] then process(m, now()) end end))
			end
		end
		return
	end
	if cls == "RemoteEvent" or cls == "UnreliableRemoteEvent" then
		if UI.hookRemote then UI.hookRemote(i) end
		return
	end
	if Rec.state == "idle" then return end
	if X.WELDS[cls] then task.defer(g(X.weld), i) end
	if MOVERS[cls] then
		local a0 = gp(i, "Attachment0")
		local c = a0 and chOf(a0)
		if c and not chOf(i) and inScope(c) then task.defer(g(logMover), i, c) end
		return
	end
	if i:IsA("BasePart") and isHB(i.Name) then
		local o = chOf(i)
		if not o or inScope(o) then task.defer(g(hookHB), i, o) end
	end
	if not (VIS[cls] or i:IsA("BasePart") or CAND[cls]) then return end
	local own = chOf(i)
	if own then
		if own == i or cls == "Folder" then return end
		if i.Parent and i.Parent:IsA("Accessory") then return end
		if i.Parent == own and i:IsA("BasePart") and own ~= me() and not hbKind(i) then return end
	end
	if i:FindFirstChildOfClass("Humanoid") then return end
	-- (3.6: a part parked far away is a pool's spare: logged when it's moved out to be used)
	if i:IsA("BasePart") and X.isParked(i.Position) then X.park(i) return end
	if X.mapOf(i) and X.mapPlain(i) then return end
	pend[i] = now()
	if not pFlush then
		pFlush = true
		task.defer(g(flush))
	end
end

---------------------------------------------------------------------------------------------------
local hookedHB, throttle = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
function hookHB(p, own)
	if hookedHB[p] then return end
	hookedHB[p] = true
	local snap = { size = p.Size, transp = p.Transparency, touch = p.CanTouch, collide = p.CanCollide, anch = p.Anchored }
	local function alive() return p.Parent ~= nil and Rec.state ~= "idle" and (not own or inScope(own)) end
	local function base(k)
		local d = describe(p)
		d.kind = k
		d.hitboxKind = hbKind(p) or "tracked"
		return d
	end
	p:GetPropertyChangedSignal("Size"):Connect(g(function()
		if not alive() then return end
		local was = snap.size
		snap.size = p.Size
		if (p.Size - was).Magnitude < 0.01 then return end
		local d = base("resized")
		d.from, d.to = was, p.Size
		log("HITBOX", own, "▣ '" .. p.Name .. "' size " .. v3s(was) .. " → " .. v3s(p.Size) .. (d.offset and (" at you " .. dw(d.offset)) or ""), d)
	end))
	p:GetPropertyChangedSignal("Transparency"):Connect(g(function()
		if not alive() then return end
		local was = snap.transp
		snap.transp = p.Transparency
		if math.abs(p.Transparency - was) < 0.01 then return end
		local d = base("visibility")
		d.from, d.to = rd(was, 3), rd(p.Transparency, 3)
		log("HITBOX", own, "▣ '" .. p.Name .. "' transparency " .. fn(was, 2) .. " → " .. fn(p.Transparency, 2), d)
	end))
	p:GetPropertyChangedSignal("CanTouch"):Connect(g(function()
		if not alive() then return end
		local was = snap.touch
		snap.touch = p.CanTouch
		local d = base("canTouch")
		d.from, d.to = was, p.CanTouch
		log("HITBOX", own, "▣ '" .. p.Name .. "' CanTouch " .. tostring(was) .. " → " .. tostring(p.CanTouch) .. (p.CanTouch and " (armed)" or ""), d)
	end))
	p:GetPropertyChangedSignal("Anchored"):Connect(g(function()
		if not alive() then return end
		local was = snap.anch
		snap.anch = p.Anchored
		local d = base("anchored")
		d.from, d.to = was, p.Anchored
		log("HITBOX", own, "▣ '" .. p.Name .. "' Anchored " .. tostring(was) .. " → " .. tostring(p.Anchored), d)
	end))
	if C.Touches then
		p.Touched:Connect(g(function(hit)
			if not alive() then return end
			local vic = chOf(hit)
			if not vic and not C.Debug then return end
			local mr = myRoot()
			local key = vic or hit
			local t = now()
			if throttle[key] and t - throttle[key] < 0.08 then return end
			throttle[key] = t
			if vic and vic ~= me() then markV(vic, "hitboxTouch") end
			local rel = mr and mr.CFrame:ToObjectSpace(hit.CFrame)
			local d = base("touch")
			d.touched, d.victim = hit.Name, vic and vic.Name or nil
			if vic then d.victimExtents = sf(vic.GetExtentsSize, vic) end
			d.offset, d.offsetCF, d.distance = rel and rel.Position, rel, rel and rd(rel.Position.Magnitude, 2)
			log("HITBOX", own, "▣ '" .. p.Name .. "' touched " .. hit.Name .. (vic and (" [VICTIM " .. vic.Name .. "]") or "") .. (rel and (" at you " .. dw(rel.Position) .. ", " .. fn(rel.Position.Magnitude, 1) .. " studs") or ""), d)
		end))
	end
end

---------------------------------------------------------------------------------------------------
local dummies = setmetatable({}, { __mode = "k" })
local function attachDummy(m)
	if dummies[m] then return end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h then return end
	dummies[m] = true
	local last = h.Health
	local c = h:GetPropertyChangedSignal("Health"):Connect(g(function()
		local hp = h.Health
		local diff = last - hp
		if diff ~= 0 then
			if diff > 0 then markV(m, "damage") end
			log("HIT", m, "dummy " .. m.Name .. " " .. fn(last, 1) .. " → " .. fn(hp, 1), { amount = rd(diff, 2), health = rd(hp, 2), target = m.Name, dummy = true })
		end
		last = hp
	end))
	cn(m.Destroying:Connect(function() c:Disconnect() end))
end
local function scanDummies()
	if not C.Dummies then return end
	local function scan(c, d)
		for _, k in pairs(c:GetChildren()) do
			if k:IsA("Model") and k:FindFirstChildOfClass("Humanoid") and any(k.Name, { "dummy", "training", "target" }) then
				attachDummy(k)
			elseif d > 0 and (k:IsA("Folder") or k:IsA("Model")) then
				scan(k, d - 1)
			end
		end
	end
	scan(workspace, 3)
end

---------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------
-- game adapters: Hero (Remotes.RunEffectMod → EffectMods.EffectsHandler.<Move>.<Func>(ctrl, assets, char, ...),
-- buffer-encoded Remotes.RemoteEvent via RemoteWrapper), plus generic effect-folder detection
local GAME = { name = "generic", dec = {} }
-- (3.21) the adapter's name, as the Record tab shows it
X.ADNAMES = { TR = "Trench (advanced session)", EX = "Examination (advanced session)", DU = "Dueling (advanced session)", CW = "CombatW (session)", TSB = "TSB / Myotherbg", HB = "Heroes Battlegrounds", Hero = "Hero (RunEffectMod)", Strike = "Strike", Chaos = "Chaos", Kage = "Kage", ZBG = "ZBG", RED = "RED (first-person)", JSDD = "JSDD (Jujutsu Shenanigans-style)", NB = "Nightbound (shooter)", PW = "Powder (zombie survival)", AUT = "AUT", DCYF = "DCYF", generic = "generic" }
function X.adapterName() return X.ADNAMES[GAME.name] or tostring(GAME.name) end
local HK = { on = false, q = {}, n = 0, q2 = false, rets = false, qw = 0, qc = 0, rc = 0, pw = 0, pc = 0, sw = 0, sc = 0 }
local QMETHODS, GCS = {}, nil
Self.hk = HK
local fxCall
do
task.defer(function()
	sec("adapter", function()
		local rm = REP:FindFirstChild("Remotes")
		local fxr = rm and rm:FindFirstChild("RunEffectMod")
		if fxr and REP:FindFirstChild("EffectMods") then
			GAME.name = "Hero"
			GAME.fxRemote = fxr
		end
		-- (3.15) The Strongest Battlegrounds-style (Myotherbg): characters in workspace.Live, effects in workspace.Thrown,
		-- ReplicatedStorage.Replication {Effect = ...} → newreplication's Dispatch (Effects/<module>.<func>)
		local rr = REP:FindFirstChild("Replication")
		if rr and rr:IsA("RemoteEvent") and workspace:FindFirstChild("Live") and workspace:FindFirstChild("Thrown") then
			GAME.name = "TSB"
			GAME.tsbRemote = rr
			GAME.fxFolder = workspace.Thrown
			X.live = workspace.Live
			pcall(X.tsbLocal)
		end
		-- (3.17) Heroes Battlegrounds: characters in workspace.Live, effects in workspace.Effects; its own moves run their
		-- effects here through shared.RunEffectsMod (EffectMods.EffectsHandler) and a few named-effect remotes / bindables
		if GAME.fxRemote and workspace:FindFirstChild("Live") then
			GAME.name = "HB"
			X.live = workspace.Live
			GAME.fxFolder = workspace:FindFirstChild("Effects") or GAME.fxFolder
			GAME.stay = {}
			for _, n in { "EffectsStay", "EffectsStayUnreliable", "EffectsStayOther", "UnreliableClientRemote", "EffectsStayClientBind", "LocalEvent",
				"LocalRemoteEvent", "ClassVFXDelivery" } do
				local r = rm:FindFirstChild(n)
				if r then GAME.stay[r] = true end
			end
			for _, b in pairs(rm:GetChildren()) do
				if b:IsA("BindableEvent") then pcall(X.hookBind, b) end
			end
			pcall(X.hbLocal)
		end
		-- (3.20) Strike: Trinity, Remotes.SwapCharacters / Skills / Visuals; characters in workspace.Living
		if rm and rm:FindFirstChild("SwapCharacters") and rm:FindFirstChild("Skills") and REP:FindFirstChild("Trinity") then
			GAME.name = "Strike"
			X.live = workspace:FindFirstChild("Living") or workspace:FindFirstChild("Live") or X.live
			pcall(X.strikeHooks)
		end
		-- (3.20) Chaos: Packet networking (ReplicatedStorage.Remotes.* are modules of packets), Shared.Movesets
		local shd = REP:FindFirstChild("Shared")
		if shd and shd:FindFirstChild("Movesets") and REP:FindFirstChild("Packages") and REP.Packages:FindFirstChild("Packet") then
			-- (3.35) Kage: the same Packet framework as Chaos - told apart by its Remotes (ChronoTickChanged / AirCombat /
			-- PrivateServer) and its Shared.Effects
			if rm and rm:FindFirstChild("ChronoTickChanged") and (rm:FindFirstChild("AirCombat") or rm:FindFirstChild("PrivateServer")) and shd:FindFirstChild("Effects") then
				GAME.name = "Kage"
				X.live = workspace:FindFirstChild("Characters") or X.live
				GAME.fxFolder = workspace:FindFirstChild("Visuals") or GAME.fxFolder
				pcall(X.kageHooks)
			else
				GAME.name = "Chaos"
				X.live = workspace:FindFirstChild("Characters") or X.live
				pcall(X.chaosHooks)
			end
		end
		-- (3.22) ZBG: RemoteEvents.ReplicationRequest + the Network module's channels, characters in workspace.Live
		local rev = REP:FindFirstChild("RemoteEvents")
		if rev and rev:FindFirstChild("ReplicationRequest") and REP:FindFirstChild("Modules") and REP.Modules:FindFirstChild("Networking") then
			GAME.name = "ZBG"
			X.live = workspace:FindFirstChild("Live") or X.live
			GAME.fxFolder = workspace:FindFirstChild("Thrown") or workspace:FindFirstChild("Effects") or GAME.fxFolder
			pcall(X.zbgHooks)
		end
		-- (3.22) RED: Assets.RemoteEvents.Main + Assets.ModuleScripts.Packets, characters in workspace.Entities
		local ast = REP:FindFirstChild("Assets")
		if ast and ast:FindFirstChild("RemoteEvents") and ast.RemoteEvents:FindFirstChild("Main") and ast:FindFirstChild("ModuleScripts")
			and ast.ModuleScripts:FindFirstChild("Packets") then
			GAME.name = "RED"
			X.live = workspace:FindFirstChild("Entities") or X.live
			GAME.fxFolder = workspace:FindFirstChild("Effects") or GAME.fxFolder
			pcall(X.redHooks)
		end
		-- (3.25) JSDD: Remotes.Replication.Reliable / Unreliable (one remote each, path + function), the client's
		-- Modules.Player.Replication, characters in workspace.Models, effects in workspace.Visuals
		local rpf = rm and rm:FindFirstChild("Replication")
		local mds = REP:FindFirstChild("Modules")
		if rpf and rpf:FindFirstChild("Reliable") and mds and mds:FindFirstChild("Player") and mds.Player:FindFirstChild("Replication") then
			GAME.name = "JSDD"
			X.live = workspace:FindFirstChild("Models") or X.live
			GAME.fxFolder = workspace:FindFirstChild("Visuals") or GAME.fxFolder
			pcall(X.jsddHooks)
		end
		-- (3.27) Nightbound: GunStorage + MeleeStorage + Events.Player, characters in workspace.Chars
		local evf = REP:FindFirstChild("Events")
		if REP:FindFirstChild("GunStorage") and REP:FindFirstChild("MeleeStorage") and evf and evf:FindFirstChild("Player") and workspace:FindFirstChild("Chars") then
			GAME.name = "NB"
			X.live = workspace.Chars
			GAME.fxFolder = workspace:FindFirstChild("Debris") or GAME.fxFolder
			pcall(X.nbHooks)
		end
		-- (3.36) AUT (A Universal Time): ReplicatedModules.EffectsHandler + Remotes.Output, characters in workspace.Living
		local rmods = REP:FindFirstChild("ReplicatedModules")
		if rmods and rmods:FindFirstChild("EffectsHandler") and rm and rm:FindFirstChild("Output") and workspace:FindFirstChild("Living") then
			GAME.name = "AUT"
			X.live = workspace.Living
			GAME.fxFolder = workspace:FindFirstChild("Effects") or GAME.fxFolder
			pcall(X.autHooks)
		end
		-- (3.36) DCYF: Modules.Warp + Events.SetCounter + Cutscenes, characters in workspace.ALIVE, effects in workspace.VFX
		if mds and mds:FindFirstChild("Warp") and evf and evf:FindFirstChild("SetCounter") and REP:FindFirstChild("Cutscenes") then
			GAME.name = "DCYF"
			X.live = workspace:FindFirstChild("ALIVE") or workspace:FindFirstChild("Live") or X.live
			GAME.fxFolder = workspace:FindFirstChild("VFX") or GAME.fxFolder
			pcall(X.dcyfHooks)
		end
		-- (3.37) Powder: GameStates.Gameplay.RoundNumber + ReplicatedFirst.ZombieReplication + workspace.Zombies, characters in workspace.Players
		local gst = REP:FindFirstChild("GameStates")
		if gst and gst:FindFirstChild("Gameplay") and game:GetService("ReplicatedFirst"):FindFirstChild("ZombieReplication") and workspace:FindFirstChild("Zombies") then
			GAME.name = "PW"
			X.live = workspace:FindFirstChild("Players") or X.live
			GAME.fxFolder = workspace:FindFirstChild("IgnoreParts") or GAME.fxFolder
			pcall(X.pwHooks)
		end
		-- (3.43) Examination: Assets.Modules.Network + Communication (nameless remotes) + Assets.Framework.Infected, everyone in
		--  workspace.Characters
		local exA = REP:FindFirstChild("Assets")
		local function exMatch(a)
			return a and a:FindFirstChild("Modules") and a.Modules:FindFirstChild("Network") and a:FindFirstChild("Framework")
				and a.Framework:FindFirstChild("Infected") and REP:FindFirstChild("Communication") ~= nil
		end
		if exMatch(exA) then
			GAME.name = "EX"
			X.live = workspace:FindFirstChild("Characters") or X.live
			task.delay(3, function() if toast then pcall(toast, "Examination detected - Record tab → Session = the advanced Examination session") end end)
		end
		X.exMatch = exMatch
		-- (3.44) Trench: the SPH gun kit (SPH_Assets + its BridgeNet remote) + Modules.Combat.EnemyArmorConfig
		local function trMatch()
			local m = REP:FindFirstChild("Modules")
			local cb = m and m:FindFirstChild("Combat")
			return REP:FindFirstChild("SPH_Assets") ~= nil and REP:FindFirstChild("SPH_BridgeNetEvent") ~= nil and cb ~= nil and cb:FindFirstChild("EnemyArmorConfig") ~= nil
		end
		X.trMatch = trMatch
		if GAME.name ~= "EX" and trMatch() then
			GAME.name = "TR"
			task.delay(3, function() if toast then pcall(toast, "Trench detected - Record tab → Session = the advanced Trench session") end end)
		end
		-- (3.41) Dueling: Remotes.PlayerCharacter.Request / Update + WeaponModulesShared; CombatW: Communication.Events (nameless
		-- remotes) + Shared.Source.GloryKill. Both are logged by the fighting-game session (X.FGS).
		local pcr = rm and rm:FindFirstChild("PlayerCharacter")
		if pcr and pcr:FindFirstChild("Request") and REP:FindFirstChild("WeaponModulesShared") then
			GAME.name = "DU"
		end
		local shd2 = REP:FindFirstChild("Shared")
		if REP:FindFirstChild("Communication") and shd2 and shd2:FindFirstChild("Source") and shd2.Source:FindFirstChild("GloryKill") then
			GAME.name = "CW"
			GAME.fxFolder = workspace:FindFirstChild("EffectsJunk") or GAME.fxFolder
		end
		-- (3.42) found on joining: run from auto-execute the game is often still loading (Dueling's ReplicatedFirst loading
		--  screen holds its folders back) - so while nothing matched, keep looking for 2 minutes and say so when it's found
		local function duFound()
			if toast then pcall(toast, "Dueling detected - Record tab → Session = the advanced Dueling session") end
			if UI and UI.refreshRecord then pcall(UI.refreshRecord) end
		end
		if GAME.name == "DU" then
			task.delay(3, duFound)
		elseif GAME.name == "generic" then
			task.spawn(function()
				for _ = 1, 240 do
					task.wait(0.5)
					if GAME.name ~= "generic" then return end
					if X.trMatch and X.trMatch() then
						GAME.name = "TR"
						if toast then pcall(toast, "Trench detected - Record tab → Session = the advanced Trench session") end
						if UI and UI.refreshRecord then pcall(UI.refreshRecord) end
						return
					end
					if X.exMatch and X.exMatch(REP:FindFirstChild("Assets")) then
						GAME.name = "EX"
						X.live = workspace:FindFirstChild("Characters") or X.live
						if toast then pcall(toast, "Examination detected - Record tab → Session = the advanced Examination session") end
						if UI and UI.refreshRecord then pcall(UI.refreshRecord) end
						return
					end
					local rm3 = REP:FindFirstChild("Remotes")
					local pc3 = rm3 and rm3:FindFirstChild("PlayerCharacter")
					if pc3 and pc3:FindFirstChild("Request") and (REP:FindFirstChild("WeaponModulesShared") or #game:GetService("CollectionService"):GetTagged("CustomCharacter") > 0) then
						GAME.name = "DU"
						duFound()
						return
					end
					local shd3 = REP:FindFirstChild("Shared")
					if REP:FindFirstChild("Communication") and shd3 and shd3:FindFirstChild("Source") and shd3.Source:FindFirstChild("GloryKill") then
						GAME.name = "CW"
						GAME.fxFolder = workspace:FindFirstChild("EffectsJunk") or GAME.fxFolder
						if toast then pcall(toast, "CombatW detected - Record tab → Session") end
						return
					end
				end
			end)
		end
		if not GAME.fxFolder then
			for _, n in { "Effects", "Visuals", "VFX", "FX", "Debris", "Fx", "Thrown" } do
				local f = workspace:FindFirstChild(n)
				if f and not f:FindFirstChildOfClass("Humanoid") then GAME.fxFolder = f break end
			end
		end
		local w = REP:FindFirstChild("RemoteWrapper")
		if w then
			for _, m in pairs(w:GetChildren()) do
				local sh = m:IsA("ModuleScript") and m:FindFirstChild("Shared")
				if sh and sh:IsA("ModuleScript") then
					local ok, mod = pcall(require, m)
					local ok2, sm = pcall(require, sh)
					if ok and ok2 and type(mod) == "table" and typeof(mod.Object) == "Instance" and type(sm) == "table" and type(sm.DecodeData) == "function" then
						GAME.dec[mod.Object] = sm.DecodeData
					end
				end
			end
		end
	end)
end)

local tplCache = setmetatable({}, { __mode = "k" })
local function dumpTpl(f)
	if tplCache[f] then return tplCache[f] end
	local out, n = {}, 0
	local function walk(x, depth, path)
		for _, c in pairs(x:GetChildren()) do
			if n >= 60 then return end
			local pth = path .. "." .. c.Name
			if c:IsA("BasePart") or c:IsA("Model") or c:IsA("Attachment") or VIS[c.ClassName] then
				local ok, d = pcall(describe, c)
				n = n + 1
				local ok2, tree = pcall(X.snap, c, { n = 0 })
				out[#out + 1] = { path = pth, class = c.ClassName, d = ok and d or nil, err = (not ok) and tostring(d) or nil, tree = ok2 and tree or nil }
			elseif c:IsA("Sound") then
				n = n + 1
				out[#out + 1] = { path = pth, class = "Sound", sound = { id = aid(c.SoundId), volume = rd(c.Volume, 3), speed = rd(c.PlaybackSpeed, 3) } }
			elseif c:IsA("Animation") then
				n = n + 1
				out[#out + 1] = { path = pth, class = "Animation", anim = aid(c.AnimationId) }
			elseif depth < 4 then
				walk(c, depth + 1, pth)
			end
		end
	end
	walk(f, 0, f.Name)
	tplCache[f] = out
	return out
end
X.dumpTpl = dumpTpl
local fxSaved = setmetatable({}, { __mode = "k" })
function fxCall(l, n)
	local mod, fnm = tostring(l[1]), tostring(l[2])
	local who, assets, others = nil, nil, {}
	for i = 3, n do
		local v = l[i]
		if typeof(v) == "Instance" then
			local c = chOf(v)
			if c then
				if not who then who = c elseif c ~= who then others[#others + 1] = c end
			elseif not v:IsDescendantOf(workspace) then
				local nd = #v:GetDescendants()
				if nd > 0 and nd > (assets and #assets:GetDescendants() or 0) then assets = v end
			end
		end
	end
	if who and who ~= me() and not inScope(who) then return end
	for _, o in pairs(others) do if who == me() and o ~= me() then markV(o, "effect") end end
	if Rec.state == "armed" and who == me() and C.StartOnFx then startRec("effect " .. mod .. "." .. fnm, "startup") end
	local o = {}
	for i = 3, n do o[#o + 1] = ser(l[i]) end
	local d = { module = mod, func = fnm, args = { table.unpack(l, 3, n) }, n = n - 2, assets = assets and sp(assets, 6) or nil, via = X.fxVia or "server" }
	if assets then X.noteAssets(assets) end
	if assets and C.Templates then
		d.templates = tplCache[assets] or {}
		X.job(function()
			d.templates = dumpTpl(assets)
		end)
		if Rec.state == "recording" and Rec.save and not fxSaved[assets] then
			fxSaved[assets] = true
			task.defer(function()
				local c = saveClone(assets, "TEMPLATE " .. mod .. "." .. fnm)
				if c then d.saved = c.Name end
			end)
		end
	end
	log("EFFECT", who, "▶ " .. mod .. "." .. fnm .. (X.fxVia == "local" and "  (fired by the game here)" or "") .. (assets and ("  assets " .. sp(assets, 6) .. " (" .. #(d.templates or {}) .. " templates)") or "") ..
		(#o > 0 and ("  (" .. table.concat(o, ", ") .. ")") or ""), d)
end

-- optional executor hooks: TweenService:Create goals and ParticleEmitter:Emit counts (only while armed/recording)
local function fxRel(i)
	if typeof(i) ~= "Instance" or mine(i) then return nil end
	local x, k = i, 0
	while x and k < 8 do
		local ev = FXSET[x]
		if ev then return "fx", ev.model end
		x, k = x.Parent, k + 1
	end
	if GAME.fxFolder and i:IsDescendantOf(GAME.fxFolder) then return "fx" end
	local cam = workspace.CurrentCamera
	if cam and i:IsDescendantOf(cam) then return "fx" end
	if i == LIGHT or i.Parent == LIGHT then return "screen" end
	if i:IsA("GuiObject") and i:IsDescendantOf(PG) then
		local sz = i.Size
		if sz.X.Scale >= 0.9 and sz.Y.Scale >= 0.9 then return "screen" end
		return nil
	end
	local c = chOf(i)
	if c and inScope(c) then return "char", c end
	if i:IsDescendantOf(workspace) then
		local pp = posOf(i)
		if pp and inR(pp) and not i:IsDescendantOf(workspace.Terrain) and (i:IsA("BasePart") or i:IsA("JointInstance") or VIS[i.ClassName] or i:IsA("DataModelMesh") or i:IsA("Decal")) then return "fx" end
	end
	return nil
end
local function lit(v)
	local t = typeof(v)
	if t == "number" then return fn(v, 4)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return qs(v)
	elseif t == "Vector3" then return v3l(v)
	elseif t == "CFrame" then return cfl(v)
	elseif t == "Color3" then return string.format("Color3.fromRGB(%d, %d, %d)", math.round(v.R * 255), math.round(v.G * 255), math.round(v.B * 255))
	elseif t == "UDim2" then return string.format("UDim2.new(%s, %s, %s, %s)", fn(v.X.Scale, 4), fn(v.X.Offset), fn(v.Y.Scale, 4), fn(v.Y.Offset))
	elseif t == "Vector2" then return string.format("Vector2.new(%s, %s)", fn(v.X), fn(v.Y))
	elseif t == "NumberRange" then return string.format("NumberRange.new(%s, %s)", fn(v.Min, 4), fn(v.Max, 4))
	elseif t == "EnumItem" then return tostring(v)
	end
	return qs(ser(v))
end
local function hkFlush()
	HK.pending = false
	local q = HK.q
	HK.q = {}
	local emits = {}
	for _, it in pairs(q) do
		local kind, inst = it[1], it[2]
		-- (3.30) the Nightbound deep session: what you send, :Emit()s
		if X.NBX and X.NBX.on then pcall(X.NBX.hk, kind, inst, it[3], it[4], it[5]) end
		-- (3.37) the Powder session: what you send and what the server answered
		if X.PWS and X.PWS.on then pcall(X.PWS.hk, kind, inst, it[3], it[4], it[5]) end
		-- (3.41) the fighting-game session
		if X.FGS and X.FGS.on then pcall(X.FGS.hk, kind, inst, it[3], it[4], it[5]) end
		-- (3.42) the Dueling session
		if X.DUS and X.DUS.on then pcall(X.DUS.hk, kind, inst, it[3], it[4], it[5]) end
		-- (3.43) the Examination session
		if X.EXS and X.EXS.on then pcall(X.EXS.hk, kind, inst, it[3], it[4], it[5]) end
		-- (3.44) the Trench session
		if X.TRS and X.TRS.on then pcall(X.TRS.hk, kind, inst, it[3], it[4], it[5]) end
		if kind == "Query" or kind == "Track" or kind == "Impulse" or kind == "Ret" or kind == "Pivot" or kind == "Sent" then
			if X.PR and X.PR.on and Rec.state ~= "idle" then pcall(X.PR.hk, kind, inst, it[3], it[4], it[5]) end
			continue
		end
		if kind == "Out" then
			if Rec.state ~= "idle" and X.outLog then pcall(X.outLog, inst, it[3], it[4]) end
			continue
		end
		-- (3.17: a tween on UI while the UI recorder runs)
		if X.ui and X.ui.on and kind == "Create" and inst.Parent then pcall(X.uiTween, inst, it[3], it[4], it[5]) end
		if Rec.state ~= "idle" and (inst.Parent or kind == "Emit") then
			local rel, who = fxRel(inst)
			if rel then
				if kind == "Create" then
					local info, goals = it[3], it[4]
					if typeof(info) == "TweenInfo" and type(goals) == "table" and HK.n < 600 then
						HK.n = HK.n + 1
						local gl, gt = {}, {}
						for k, v in pairs(goals) do
							gl[#gl + 1] = tostring(k) .. " = " .. lit(v)
							gt[#gt + 1] = tostring(k) .. "→" .. ser(v)
						end
						table.sort(gl)
						local d = { kind = "tween", target = sp(inst, 5), class = inst.ClassName, name = inst.Name, time = rd(info.Time, 4), style = info.EasingStyle.Name,
							dir = info.EasingDirection.Name, delay = rd(info.DelayTime, 4), rep = info.RepeatCount, rev = info.Reverses, goals = gl, rel = rel }
						local ev = log(rel == "screen" and "SCREEN" or "TWEEN", who, "⤳ " .. inst.ClassName .. " '" .. sp(inst, 3) .. "' " .. table.concat(gt, ", ") ..
							"  " .. fn(d.time, 3) .. "s " .. d.style .. " " .. d.dir .. (d.delay > 0 and (" delay " .. fn(d.delay, 3)) or "") .. (d.rep ~= 0 and (" ×" .. d.rep) or "") .. (d.rev and " reverses" or ""), d)
						if ev then ev.t = it[5] end
					end
				elseif kind == "Emit" then
					local root = inst
					local x, k = inst.Parent, 0
					while x and x ~= workspace and k < 6 do
						if FXSET[x] or (GAME.fxFolder and x.Parent == GAME.fxFolder) then root = x end
						x, k = x.Parent, k + 1
					end
					local b = emits[root]
					if not b then b = { t = it[5], who = who, list = {}, total = 0 } emits[root] = b end
					local cnt = tonumber(it[3]) or 0
					local lr = X.loopOf[inst]
					if lr and #lr.emits < 400 then lr.emits[#lr.emits + 1] = it[5] end
					b.list[#b.list + 1] = { name = inst.Name, count = cnt, path = sp(inst, 3) }
					b.total = b.total + cnt
				end
			end
		end
	end
	for root, b in pairs(emits) do
		local names = {}
		for i2, x in pairs(b.list) do
			if i2 > 12 then names[#names + 1] = "…" break end
			names[#names + 1] = x.name .. "×" .. fn(x.count)
		end
		local ev = log("VFX", b.who, "✸ :Emit on " .. #b.list .. " emitter(s) in '" .. sp(root, 3) .. "' total " .. fn(b.total) .. "  " .. table.concat(names, " "),
			{ kind = "emit", root = sp(root, 5), emits = b.list, total = b.total })
		if ev then ev.t = b.t end
		-- (3.8: an effect that was only ever :Emit()ted - moved into place after it appeared, or reused - logged now,
		-- where it is)
		if Rec.state == "recording" and root.Parent and not FXSET[root] and not chOf(root) and (root:IsA("BasePart") or root:IsA("Model") or root:IsA("Attachment")) then
			pcall(X.lateFx, root, b.t)
		end
	end
end
local function hkPush(kind, inst, a, b2)
	local q = HK.q
	q[#q + 1] = { kind, inst, a, b2, os.clock() }
	if not HK.pending then
		HK.pending = true
		task.defer(g(hkFlush))
	end
end
task.spawn(function()
	sec("hooks", function()
		if not C.Hooks or typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then return end
		local cc = typeof(checkcaller) == "function" and checkcaller or function() return false end
		local wrap = typeof(newcclosure) == "function" and newcclosure or function(f) return f end
		QMETHODS = { Raycast = true, Blockcast = true, Spherecast = true, Shapecast = true, GetPartBoundsInBox = true, GetPartBoundsInRadius = true, GetPartsInPart = true }
		GCS = typeof(getcallingscript) == "function" and getcallingscript or nil
		local old
		old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if HK.on then
				-- (3.16: the method name first - cheap - and only then whether it's the logger's own call)
				local m = getnamecallmethod()
				if m == "Create" then
					if self == TS and not cc() then
						local i, info, goals = ...
						if typeof(i) == "Instance" then hkPush("Create", i, info, goals) end
					end
				elseif m == "Emit" then
					if typeof(self) == "Instance" and self.ClassName == "ParticleEmitter" and not cc() then
						hkPush("Emit", self, (...))
					end
				elseif m == "FireServer" or m == "InvokeServer" then
					-- (3.27) what you send - an adapter that asks for it (Nightbound: its combat is all in what you send)
					local outs = GAME.outRemotes
					if HK.q2 and not (outs and outs[self]) and typeof(self) == "Instance" and not cc() then
						-- (3.34) everything you send while recording: your inputs' exact times
						local t = os.clock()
						if t - HK.sw > 1 then HK.sw, HK.sc = t, 0 end
						HK.sc = HK.sc + 1
						if HK.sc <= 40 then hkPush("Sent", self, table.pack(...), m) end
					end
					if outs and outs[self] and not cc() then
						hkPush("Out", self, table.pack(...), m)
						-- (3.33) and what the server answered (Nightbound: Buy / Sell / Refill / Equip / Reload...)
						if m == "InvokeServer" and HK.rets then
							local r = table.pack(old(self, ...))
							hkPush("Ret", self, r, m)
							return table.unpack(r, 1, r.n)
						end
					end
				elseif HK.q2 and QMETHODS[m] then
					-- (3.33) the game's own hitbox / ray queries: where, how big, what they found, which script
					if self == workspace and not cc() then
						local t = os.clock()
						if t - HK.qw > 1 then HK.qw, HK.qc, HK.rc = t, 0, 0 end
						local ray = m == "Raycast"
						if ray then HK.rc = HK.rc + 1 else HK.qc = HK.qc + 1 end
						if (ray and HK.rc <= 30) or (not ray and HK.qc <= 150) then
							local scr = GCS and GCS() or nil
							local r = old(self, ...)
							hkPush("Query", self, table.pack(...), { m, r, scr })
							return r
						end
					end
				elseif HK.q2 and (m == "Play" or m == "Stop" or m == "AdjustSpeed" or m == "AdjustWeight") then
					-- (3.33) animation calls by the game's code: fades, weights, speeds
					if typeof(self) == "Instance" and self.ClassName == "AnimationTrack" and not cc() then
						hkPush("Track", self, table.pack(...), m)
					end
				elseif HK.q2 and (m == "ApplyImpulse" or m == "ApplyAngularImpulse" or m == "ApplyImpulseAtPosition") then
					if typeof(self) == "Instance" and not cc() then hkPush("Impulse", self, table.pack(...), m) end
				elseif HK.q2 and (m == "PivotTo" or m == "SetPrimaryPartCFrame") then
					-- (3.34) the game's scripts placing a character / effect (grabs, holds, teleports, projectiles)
					if typeof(self) == "Instance" and not cc() then
						local t = os.clock()
						if t - HK.pw > 1 then HK.pw, HK.pc = t, 0 end
						HK.pc = HK.pc + 1
						if HK.pc <= 90 then hkPush("Pivot", self, (...), m) end
					end
				end
			end
			return old(self, ...)
		end))
		HK.installed = true
		HK.restore = function() pcall(hookmetamethod, game, "__namecall", old) end
	end)
end)
end
local hrems = setmetatable({}, { __mode = "k" })
local rIgnore = lst(C.RIgnore)
local RHINT = { "replication", "replicate", "replicator", "state", "sync", "update", "gameevent", "action" }
local function rSubj(a)
	local function ck(v, d)
		if typeof(v) == "Instance" then return chOf(v) end
		if type(v) == "table" and d < 2 then
			for _, x in pairs(v) do
				local c = ck(x, d + 1)
				if c then return c end
			end
		end
	end
	for _, x in pairs(a) do
		local c = ck(x, 0)
		if c then return c end
	end
end
local function rLabel(a)
	for _, x in pairs(a) do
		if type(x) == "table" then
			for _, k in { "Effect", "effect", "Move", "move", "Name", "name", "Skill", "skill", "Request", "Ability", "Action", "Type" } do
				if type(x[k]) == "string" then return x[k] end
			end
		elseif type(x) == "string" and #x < 40 then
			return x
		end
	end
end
function hookRem(re)
	if hrems[re] then return end
	hrems[re] = true
	re.OnClientEvent:Connect(g(function(...)
		if Rec.state == "idle" then return end
		local a = table.pack(...)
		local l = {}
		for i = 1, a.n do l[i] = a[i] end
		local dec = GAME.dec[re]
		if dec then
			local hb2 = false
			for i = 1, a.n do if typeof(l[i]) == "buffer" then hb2 = true end end
			if hb2 then
				local r = table.pack(pcall(dec, table.unpack(l, 1, a.n)))
				if r[1] then
					l = {}
					for i = 2, r.n do l[i - 1] = r[i] end
					a = { n = r.n - 1 }
				end
			end
		end
		if re == GAME.fxRemote then return fxCall(l, a.n) end
		-- (3.22) a remote an adapter reads itself (ZBG's ReplicationRequest / channels, RED's packet remote)
		if GAME.remoteFn and GAME.remoteFn[re] then return GAME.remoteFn[re](l, a.n) end
		-- (3.20) a named-effect remote (Strike's Visuals): its first string is the effect's name
		if GAME.namedRemote and GAME.namedRemote[re] then
			local nm, rest = nil, { n = 0 }
			for i = 1, a.n do
				if nm == nil and type(l[i]) == "string" and l[i] ~= "DoEffect" then nm = l[i]
				elseif not (type(l[i]) == "string" and l[i] == "DoEffect") then rest.n = rest.n + 1 rest[rest.n] = l[i] end
			end
			return X.namedFx(GAME.namedRemote[re], nm or "?", rest, "server")
		end
		if GAME.stay and GAME.stay[re] then return X.stayCall(re, l, a.n, "server") end
		if GAME.tsbRemote and re == GAME.tsbRemote and type(l[1]) == "table" then return X.tsbCall(l[1], "server") end
		pcall(X.heroCall, l, a.n, re)
		local rep = C.RepSpy and any(re.Name, RHINT)
		if not rep and (not C.Remotes or any(re.Name, rIgnore)) then return end
		local s = rSubj(l)
		if s and s ~= me() and not inScope(s) then return end
		if s and s ~= me() then markV(s, "remote") end
		if Rec.state == "armed" and C.StartOnRemote and s == me() then startRec("remote " .. re.Name, "startup") end
		local o = {}
		for i = 1, a.n do o[i] = ser(l[i]) end
		local lbl = rLabel(l)
		log(rep and "REPLICATION" or "REMOTE", s, (rep and "⇄ " or "⇠ ") .. re.Name .. (lbl and (" [" .. lbl .. "]") or "") .. " " .. table.concat(o, ", "),
			{ remote = sp(re, 4), class = re.ClassName, label = lbl, args = l, n = a.n, replication = rep or nil })
	end))
end
UI.hookRemote = hookRem

---------------------------------------------------------------------------------------------------
local cam = { fov = 70, run = nil, stable = 0, look = nil, up = nil, ema = 0, shake = nil, cut = nil, ctype = nil }
local snapP = setmetatable({}, { __mode = "k" })
local PP = {
	ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
	BlurEffect = { "Enabled", "Size" }, BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
	DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
	SunRaysEffect = { "Enabled", "Intensity", "Spread" },
}
local function sig(e)
	local p = PP[e.ClassName]
	if not p then return nil end
	local o = {}
	for _, k in pairs(p) do o[k] = e[k] end
	return o
end
local function snapPosts()
	for _, r in { LIGHT, workspace.CurrentCamera } do
		if r then for _, e in pairs(r:GetChildren()) do if PP[e.ClassName] then snapP[e] = sig(e) end end end
	end
end
local function checkPosts()
	if not C.Screen then return end
	for _, r in { LIGHT, workspace.CurrentCamera } do
		if r then
			for _, e in pairs(r:GetChildren()) do
				if PP[e.ClassName] then
					local o, n = snapP[e], sig(e)
					if o then
						local ch = {}
						for k, v in pairs(n) do if o[k] ~= v then ch[#ch + 1] = k .. " " .. ser(o[k]) .. "→" .. ser(v) end end
						if #ch > 0 then log("SCREEN", nil, "~ " .. e.ClassName .. " '" .. e.Name .. "': " .. table.concat(ch, ", "), { kind = "change", class = e.ClassName, name = e.Name }) end
					end
					snapP[e] = n
				end
			end
		end
	end
end
local function onScreen(e)
	if Rec.state == "idle" or not C.Screen or mine(e) then return end
	if not (e:IsA("PostEffect") or e:IsA("Atmosphere") or e:IsA("Sky")) then return end
	snapP[e] = sig(e)
	local d = { kind = "added", class = e.ClassName, name = e.Name }
	log("SCREEN", nil, "+ " .. e.ClassName .. " '" .. e.Name .. "'", d)
	local t0 = now()
	if Rec.state == "recording" then pcall(X.watchChanges, e, d, t0) end
	local c
	c = e.AncestryChanged:Connect(function(_, p)
		if p == nil then
			c:Disconnect()
			d.lifetime = rd(now() - t0, 3)
			log("SCREEN", nil, "- " .. e.ClassName .. " '" .. e.Name .. "' removed after " .. fn(d.lifetime, 3) .. "s", { kind = "removed", class = e.ClassName, name = e.Name })
		end
	end)
end
local gBatch, gFlush = {}, false
local function onGui(gui)
	if Rec.state == "idle" or not C.Screen or mine(gui) then return end
	if not (gui:IsA("ScreenGui") or gui:IsA("GuiObject")) then return end
	gBatch[gui] = true
	if gFlush then return end
	gFlush = true
	task.defer(g(function()
		gFlush = false
		local b = gBatch
		gBatch = {}
		for i in pairs(b) do
			local n, skip = i.Parent, false
			while n and n ~= PG do
				if b[n] then skip = true break end
				n = n.Parent
			end
			if not skip and i.Parent then
				local im = {}
				for _, d in pairs(i:GetDescendants()) do
					if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and #im < 4 then
						local id = aid(d.Image)
						if id then im[#im + 1] = id end
					end
				end
				log("SCREEN", nil, "▢ overlay " .. i.ClassName .. " '" .. i.Name .. "'" .. (#im > 0 and (" images " .. table.concat(im, ", ")) or ""), { kind = "overlay", class = i.ClassName, name = i.Name, images = im })
			end
		end
	end))
end
-- a scripted camera (a cutscene): every frame of it, relative to your root part at that moment, until the camera
-- goes back to normal; written out as one "Cutscene" entry with its frames
function X.cutEnd(c)
	local k = cam.cut
	if not k then return end
	cam.cut = nil
	local dur = now() - k.t
	if #k.frames < 2 then return end
	local ev = log("CAMERA", nil, "cutscene camera " .. fn(dur, 2) .. "s (" .. #k.frames .. " frames, " .. k.ctype .. ")",
		{ kind = "cutscene", duration = rd(dur, 3), ctype = k.ctype, subject = k.subject, frames = k.frames, fovFrom = k.fov0, fovTo = rd(c and c.FieldOfView or 0, 2) })
	if ev then ev.t = k.t end
	cam.look, cam.fov, cam.rel = nil, c and c.FieldOfView or cam.fov, nil
end
function X.cutStep(c)
	local myHum = me() and me():FindFirstChildOfClass("Humanoid")
	local subj = c.CameraSubject
	local ct = c.CameraType
	if cam.ctype ~= ct then
		if cam.ctype then
			log("CAMERA", nil, "camera type " .. cam.ctype.Name .. " → " .. ct.Name, { kind = "type", from = cam.ctype.Name, to = ct.Name })
		end
		cam.ctype = ct
	end
	local scripted = ct == Enum.CameraType.Scriptable or ct == Enum.CameraType.Fixed or ct == Enum.CameraType.Attach
		or ct == Enum.CameraType.Watch or (subj ~= nil and myHum ~= nil and subj ~= myHum and not (subj:IsA("BasePart") and subj:IsDescendantOf(me())))
	if not scripted then
		if cam.cut then X.cutEnd(c) end
		return false
	end
	local r = myRoot()
	if not cam.cut then
		local sn = subj and (subj:IsDescendantOf(me() or game) and ("yours: " .. subj.Name) or wname(subj:FindFirstAncestorOfClass("Model")) .. "." .. subj.Name) or "none"
		cam.cut = { t = now(), frames = {}, ctype = ct.Name, subject = sn, fov0 = rd(cam.fov, 2) }
		cam.run, cam.shake = nil, nil
	end
	local k = cam.cut
	Rec.lastAct = now()
	if #k.frames >= 4000 then return true end
	local rel = r and r.CFrame:ToObjectSpace(c.CFrame) or c.CFrame
	local rx, ry, rz = rel:ToEulerAnglesYXZ()
	local p = rel.Position
	local f = { rd(now() - k.t, 3), rd(p.X, 2), rd(p.Y, 2), rd(p.Z, 2), rd(math.deg(rx), 2), rd(math.deg(ry), 2), rd(math.deg(rz), 2), rd(c.FieldOfView, 2) }
	local l = k.frames[#k.frames]
	if l and l[2] == f[2] and l[3] == f[3] and l[4] == f[4] and l[5] == f[5] and l[6] == f[6] and l[7] == f[7] and l[8] == f[8] then return true end
	k.frames[#k.frames + 1] = f
	return true
end
local function camStep(dt)
	if Rec.state == "idle" or not C.Cam then return end
	local c = workspace.CurrentCamera
	if not c then return end
	if Rec.state == "recording" and X.cutStep(c) then return end
	X.offsetShake(dt)
	local fov = c.FieldOfView
	if math.abs(fov - cam.fov) > 0.15 then
		if not cam.run then cam.run = { t = now(), from = cam.fov, peak = fov } end
		local r = cam.run
		if math.abs(fov - r.from) > math.abs(r.peak - r.from) then r.peak = fov r.peakT = now() end
		cam.stable = 0
	elseif cam.run then
		cam.stable = cam.stable + dt
		if cam.stable > 0.12 then
			local r = cam.run
			cam.run = nil
			local ev = log("CAMERA", nil, "FOV " .. fn(r.from, 1) .. " → " .. fn(r.peak, 1) .. " → " .. fn(fov, 1) .. " over " .. fn(now() - r.t, 2) .. "s",
				{ kind = "fov", from = rd(r.from, 2), peak = rd(r.peak, 2), to = rd(fov, 2), duration = rd(now() - r.t, 3), peakAt = r.peakT and rd(r.peakT - r.t, 3) or 0 })
			if ev then ev.t = r.t end
		end
	end
	cam.fov = fov
	local cf = c.CFrame
	local look, up = cf.LookVector, cf.UpVector
	if cam.look then
		local a = math.deg(math.acos(math.clamp(look:Dot(cam.look), -1, 1)))
		local b = math.deg(math.acos(math.clamp(up:Dot(cam.up), -1, 1)))
		local mag = a + b * 0.5
		local jit = math.abs(mag - cam.ema)
		cam.ema = cam.ema + (mag - cam.ema) * 0.15
		-- (3.2: position shakes too - the camera jittering against what it looks at, not just turning)
		local rel = cf.Position - c.Focus.Position
		if cam.rel then
			local pj = (rel - cam.rel).Magnitude
			local pjit = math.abs(pj - (cam.pema or 0))
			cam.pema = (cam.pema or 0) + (pj - (cam.pema or 0)) * 0.15
			if pjit > 0.12 then
				jit = math.max(jit, C.Shake + 0.01)
				mag = math.max(mag, pjit * 4)
			end
		end
		cam.rel = rel
		if jit > C.Shake then
			if not cam.shake then cam.shake = { t = now(), peak = 0, n = 0, quiet = 0 } end
			cam.shake.peak = math.max(cam.shake.peak, mag)
			cam.shake.n = cam.shake.n + 1
			cam.shake.quiet = 0
		elseif cam.shake then
			cam.shake.quiet = cam.shake.quiet + dt
			if cam.shake.quiet > 0.12 then
				local s = cam.shake
				cam.shake = nil
				if s.n >= 3 then
					local ev = log("CAMERA", nil, "shake ~" .. fn(now() - s.t - s.quiet, 2) .. "s, strength ~" .. fn(s.peak, 2) .. "°",
						{ kind = "shake", duration = rd(now() - s.t - s.quiet, 3), strength = rd(s.peak, 3) })
					if ev then ev.t = s.t end
				end
			end
		end
	end
	cam.look, cam.up = look, up
end

---------------------------------------------------------------------------------------------------
local lastVel = setmetatable({}, { __mode = "k" })
local acc = 0
local function vsample(r)
	if not r then return nil, 0 end
	local v = r.AssemblyLinearVelocity
	return ldir(v), rd(v.Magnitude, 2)
end
-- one motion sample of a spawned effect (only when something changed)
local function sampleFx(e, t)
	if #e.samples >= 150 then return end
	local ins = e.inst
	local cf = cfOf(ins)
	-- (3.16: read into locals; a sample is only made when something changed - the same samples as before, far less garbage)
	local pos, rot, size, transp, vel, scale, decal
	if cf and Rec.startCF then
		local rc = Rec.startCF:ToObjectSpace(cf)
		pos = rc.Position
		-- (3.12: which way it faces too, from where you started - degrees)
		local rx, ry, rz = rc:ToOrientation()
		rot = Vector3.new(math.deg(rx), math.deg(ry), math.deg(rz))
	end
	local isPart = e.isPart
	if isPart == nil then isPart = ins:IsA("BasePart") e.isPart = isPart end
	if isPart then
		size = ins.Size
		transp = rd(ins.Transparency, 3)
		local sm = ins:FindFirstChildOfClass("SpecialMesh")
		if sm then scale = sm.Scale end
		local dc = ins:FindFirstChildWhichIsA("Decal")
		if dc then decal = rd(dc.Transparency, 3) end
	end
	local last = e.samples[#e.samples]
	if not last or (pos and last.pos and (pos - last.pos).Magnitude > 0.05) or (rot and last.rot and (rot - last.rot).Magnitude > 1) or (size and last.size and (size - last.size).Magnitude > 0.05) or transp ~= last.transparency
		or (scale and last.scale and (scale - last.scale).Magnitude > 0.05) or decal ~= last.decal then
		if isPart then vel = ldir(gp(ins, "AssemblyLinearVelocity") or Vector3.zero) end
		e.samples[#e.samples + 1] = { t = rd(t - e.born, 3), pos = pos, rot = rot, size = size, transparency = transp, vel = vel, scale = scale, decal = decal }
		e.ev.data.motion = e.samples
	end
end
-- (3.16) characters by name (for following the one on screen) - rebuilt 10 times a second, not searched every frame
X.byName = {}
function X.indexNames()
	local idx = {}
	for c in pairs(tracked) do
		if c.Parent then
			local l = idx[c.Name]
			if not l then l = {} idx[c.Name] = l end
			l[#l + 1] = c
		end
	end
	X.byName = idx
end
-- (3.16) one loop for every character in scope: any track playing on their Animators that wasn't announced
X.pollAt = 0
function X.pollAnims()
	if Rec.state == "idle" then return end
	local t = now()
	if t - X.pollAt < 1 / math.max(C.AnimPollHz, 1) then return end
	X.pollAt = t
	for m, info in pairs(tracked) do
		if m.Parent and inScope(m) then
			for _, an2 in pairs(info.animators) do
				if an2.Parent then
					for _, tr in pairs(sf(function() return an2:GetPlayingAnimationTracks() end) or {}) do
						if not live[tr] and not (X.dupTr and X.dupTr[tr]) then pcall(onAnim, m, tr, true) end
					end
				end
			end
		end
	end
end
local function tick()
	local t = now()
	local r = myRoot()
	X.indexNames()
	if Rec.state == "recording" then
		local pg2 = X.ping()
		if pg2 and #Rec.pings < 900 then Rec.pings[#Rec.pings + 1] = pg2 end
		for m, info in pairs(Rec.victims) do
			local h = m.Parent and m:FindFirstChildOfClass("Humanoid")
			if h then info.hp, info.maxhp = rd(h.Health, 2), rd(h.MaxHealth, 2) end
		end
	end
	if C.Others and Rec.state == "recording" and r and not Rec.noVic then
		for _, p in pairs(P:GetPlayers()) do
			local c = p.Character
			if c and c ~= me() then
				local cr = rootOf(c)
				if cr and (cr.Position - r.Position).Magnitude <= C.VRadius then markV(c, "proximity") end
			end
		end
		for m in pairs(dummies) do
			local dr = rootOf(m)
			if dr and (dr.Position - r.Position).Magnitude <= C.VRadius then markV(m, "proximity") end
		end
	end
	if C.Tags then
		for m, info in pairs(tracked) do
			if m.Parent and inScope(m) then
				local cur = {}
				for _, tg in pairs(m:GetTags()) do
					cur[tg] = true
					if not info.tags[tg] then log("STATE", m, "+ tag '" .. tg .. "'", { kind = "tagAdded", tag = tg }) end
				end
				for tg in pairs(info.tags) do
					if not cur[tg] then log("STATE", m, "- tag '" .. tg .. "'", { kind = "tagRemoved", tag = tg }) end
				end
				info.tags = cur
			end
		end
	end
	for tr, a in pairs(live) do
		local tp = gp(tr, "TimePosition") or 0
		if a.tp and tp < a.tp - 0.15 then
			log("ANIM", a.model, "⤺ " .. (a.ev.data.name or "?") .. " time jump " .. fn(a.tp, 2) .. "s → " .. fn(tp, 2) .. "s", { kind = "timejump", id = a.ev.data.id, from = rd(a.tp, 3), to = rd(tp, 3) })
		end
		a.tp = tp
		if math.abs(tr.Speed - a.speed) > 0.01 then
			log("ANIM", a.model, "⏩ " .. (a.ev.data.name or "?") .. " speed " .. fn(a.speed, 2) .. " → " .. fn(tr.Speed, 2), { kind = "speed", id = a.ev.data.id, from = rd(a.speed, 3), to = rd(tr.Speed, 3), at = rd(tp, 3) })
			a.speed = tr.Speed
		end
	end
	for i = #logged, 1, -1 do
		local e = logged[i]
		if not e.inst.Parent or t - e.born > 8 then
			table.remove(logged, i)
		elseif t - e.born > 3 then
			sampleFx(e, t)
		end
	end
	checkPosts()
	if Rec.state == "recording" then
		local el = t - Rec.t0
		local busy = false
		for tr, a in pairs(live) do
			if a.model == me() and not tr.Looped and tr.Priority.Value >= Enum.AnimationPriority.Action.Value then busy = true break end
		end
		local lim = (Rec.adv and Rec.phase == "startup") and math.max(C.IdleStop, 4) or C.IdleStop
		if Rec.focus and Rec.focus.kind == "auto" then
			-- (3.19: an Auto-tab move: done when nothing of yours / the dummy's has happened for 2.5s (a cutscene keeps it going))
			-- (3.20: on what you do - your attack's animation and your own effects / hitboxes / motion - not on the dummy or
			-- leftover sounds; 0.9s after your last one, once no attack of yours is playing)
			local quiet = t - math.max(X.meAt or Rec.t0, X.swingAt or 0, X.fastAt or 0, Rec.t0)
			if el > 40 or (el > 0.8 and not busy and quiet > 0.9) then stopRec(el > 40 and "max length" or "done") end
		elseif Rec.focus then
			-- (3.13: a Combat-tab recording stops when you're done: no attack of yours playing, no input, not moving fast)
			local f = Rec.focus
			local last = math.max(X.swingAt or Rec.t0, X.inAt or Rec.t0, X.fastAt or Rec.t0, Rec.t0)
			-- (3.24: a dash that hits waits for the hit - its sounds on them, their knockback - 2s)
			local wait = (f.kind == "dash" and (f.hit and 2 or 1)) or (f.kind == "block" and 1.5) or (C.ComboGap + 0.6)
			if el > 20 or (el > 0.5 and not busy and t - last > wait) then stopRec(el > 20 and "max length" or "done") end
		elseif el > C.MaxLen or (el > C.MinLen and not busy and t - Rec.lastAct > lim) then
			stopRec(el > C.MaxLen and "max length" or "idle")
		end
	end
end

-- (3.2) shakes done through your Humanoid's CameraOffset (many games shake the camera that way)
function X.offsetShake(dt)
	-- (3.18) HB: MauioShakeOffset (a Vector3 the camera is moved by, set every frame) - in studs
	do
		local cam = workspace.CurrentCamera
		local o = cam and cam:GetAttribute("MauioShakeOffset")
		if typeof(o) == "Vector3" then
			local m = o.Magnitude
			local k = X.msh
			if m > 0.01 then
				if not k then k = { t = now(), peak = 0, quiet = 0 } X.msh = k end
				k.peak = math.max(k.peak, m)
				k.quiet = 0
			elseif k then
				k.quiet = k.quiet + dt
				if k.quiet > 0.1 then
					X.msh = nil
					local dur = now() - k.t - k.quiet
					if dur > 0.02 then
						local ev = log("CAMERA", nil, "shake (MauioShakeOffset) ~" .. fn(dur, 2) .. "s, up to " .. fn(k.peak, 2) .. " studs",
							{ kind = "shake", duration = rd(dur, 3), strength = rd(k.peak, 3), source = "MauioShakeOffset (studs, camera moved)" })
						if ev then ev.t = k.t end
					end
				end
			end
		end
	end
	local ch = me()
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local o = hum.CameraOffset
	local m = o.Magnitude
	local k = X.osh
	if m > 0.03 then
		if not k then k = { t = now(), peak = 0, quiet = 0 } X.osh = k end
		k.peak = math.max(k.peak, m)
		k.quiet = 0
	elseif k then
		k.quiet = k.quiet + dt
		if k.quiet > 0.1 then
			X.osh = nil
			local dur = now() - k.t - k.quiet
			if dur > 0.02 then
				local ev = log("CAMERA", nil, "shake (CameraOffset) ~" .. fn(dur, 2) .. "s, up to " .. fn(k.peak, 2) .. " studs",
					{ kind = "shake", duration = rd(dur, 3), strength = rd(k.peak, 3), source = "CameraOffset (studs)" })
				if ev then ev.t = k.t end
			end
		end
	end
end

-- (3.1) your root's recent CFrames, so things can be measured from where you were at a given moment
X.rh = {}
function X.rootPush()
	local r = myRoot()
	if not r then return end
	local t = now()
	local h = X.rh
	local cam = workspace.CurrentCamera
	h[#h + 1] = { t, r.CFrame, cam and cam.CFrame }
	-- (3.16: the oldest half dropped now and then - not a shift every frame)
	if #h > 480 then X.rh = table.move(h, #h - 239, #h, 1, {}) end
end
function X.camAt(t)
	local h = X.rh
	for k = #h, 1, -1 do
		if h[k][1] <= t then return h[k][3] end
	end
	return h[1] and h[1][3] or nil
end
function X.rootAt(t)
	local h = X.rh
	for k = #h, 1, -1 do
		if h[k][1] <= t then return h[k][2] end
	end
	return h[1] and h[1][2] or nil
end

-- one point of a path: kept when it's been 0.1s, or the velocity changed, or it left the straight line
function X.keep(l, t, pos, vel)
	local last = l[#l]
	if not last then return true end
	local dt = t - last.t
	if dt >= 0.1 then return true end
	if (pos - last.wp).Magnitude > 30 then return true end
	if (vel - last.vw).Magnitude > 1.5 then return true end
	return ((last.wp + last.vw * dt) - pos).Magnitude > 0.2
end
function X.paths()
	if Rec.state ~= "recording" or not Rec.startCF then return end
	local r = myRoot()
	if not r then return end
	local t = now() - Rec.t0
	local v = r.AssemblyLinearVelocity
	if #Rec.path < 2500 and X.keep(Rec.path, t, r.Position, v) then
		Rec.path[#Rec.path + 1] = { t = rd(t, 3), pos = Rec.startCF:ToObjectSpace(r.CFrame).Position, vel = ldir(v), speed = rd(v.Magnitude, 2), wp = r.Position, vw = v, cf = r.CFrame }
	end
	Rec.peak = math.max(Rec.peak or 0, v.Magnitude)
	for m, info in pairs(Rec.victims) do
		local vr = m.Parent and rootOf(m)
		-- (another character with the same name closer to you is the one on screen: follow that one)
		for _, c in ipairs(X.byName[m.Name] or {}) do
			if c ~= m and c.Parent then
				local cr = rootOf(c)
				if cr and vr and (cr.Position - r.Position).Magnitude + 1 < (vr.Position - r.Position).Magnitude then vr = cr end
			end
		end
		if vr then
			local l = Rec.vpaths[m]
			if not l then l = {} Rec.vpaths[m] = l end
			local vv = vr.AssemblyLinearVelocity
			if #l < 2500 and X.keep(l, t, vr.Position, vv) then
				local rel = r.CFrame:ToObjectSpace(vr.CFrame)
				local lx, ly, lz = rel:ToOrientation()
				local dist = rd((vr.Position - r.Position).Magnitude, 2)
				l[#l + 1] = { t = rd(t, 3), pos = Rec.startCF:ToObjectSpace(vr.CFrame).Position, rel = rel.Position, yaw = rd(math.deg(ly), 1),
					vel = ldir(vv), speed = rd(vv.Magnitude, 2), dist = dist, wp = vr.Position, vw = vv, cf = vr.CFrame }
				info.minDist = math.min(info.minDist or 1e9, dist)
				info.peak = math.max(info.peak or 0, vv.Magnitude)
			end
		end
	end
end

---------------------------------------------------------------------------------------------------
-- (3.6) whole-world logging: where things really are (world CFrames), teleports, maps brought in (Hero's
-- ExtraMapCloneIn city), the template each effect was cloned from, animated effect rigs (wings, hands,
-- buildings), copies of characters (a body left behind), pooled parts (moved out of a part cache instead of
-- being created), Hero's own calls (cutscene cameras with their keyframes, QTEs, map clones, tproot)
X.far = {}            -- effects that were out of range when they appeared: looked at again after a teleport
X.maps = setmetatable({}, { __mode = "k" })
X.copies = setmetatable({}, { __mode = "k" })
X.parked = setmetatable({}, { __mode = "k" })
X.pooled = setmetatable({}, { __mode = "k" })
X.fxRigs = setmetatable({}, { __mode = "k" })
X.recentAssets = {}
X.nParked = 0
X.measureAt = setmetatable({}, { __mode = "k" })
X.rigFx = setmetatable({}, { __mode = "k" })
X.rigDone = setmetatable({}, { __mode = "k" })     -- (3.9: rigs logged as effects - kept, for when they come in range later)
X.mapsLogged = setmetatable({}, { __mode = "k" })

-- a value written out in full (CFrames to the 1/1000th, instances by path) - for Hero's calls
function X.full(v, d)
	d = d or 0
	local t = typeof(v)
	if t == "CFrame" then
		local p, rx, ry, rz = v.Position, v:ToOrientation()
		return string.format("CFrame.new(%s, %s, %s) * CFrame.fromOrientation(%s, %s, %s)", fn(p.X, 3), fn(p.Y, 3), fn(p.Z, 3), fn(rx, 5), fn(ry, 5), fn(rz, 5))
	elseif t == "Vector3" then return string.format("Vector3.new(%s, %s, %s)", fn(v.X, 3), fn(v.Y, 3), fn(v.Z, 3))
	elseif t == "number" then return fn(v, 4)
	elseif t == "string" then return qs(#v > 200 and string.sub(v, 1, 200) or v)
	elseif t == "boolean" or t == "nil" or t == "EnumItem" then return tostring(v)
	elseif t == "Instance" then
		local c = chOf(v)
		local who = c and (isMe(c) and (c == LP.Character and "YOU" or "COPY OF YOU") or c.Name)
		return qs("<" .. v.ClassName .. " " .. (who and (who .. (v ~= c and ("." .. v.Name) or "")) or v:GetFullName()) .. ">")
	elseif t == "table" then
		if d >= 3 then return "{…}" end
		local o, n = {}, 0
		for k, x in pairs(v) do
			n = n + 1
			if n > 30 then o[#o + 1] = "--[[…]]" break end
			o[#o + 1] = (type(k) == "number" and "" or ("[" .. qs(tostring(k)) .. "] = ")) .. X.full(x, d + 1)
		end
		return "{ " .. table.concat(o, ", ") .. " }"
	end
	return qs("<" .. t .. ">")
end

-- where an effect came from: the template in ReplicatedStorage with its name and class whose insides match best
-- (a template folder the game just used counts for a lot - e.g. ScatterNormal's Hand vs ScatterFinisher's Hand)
function X.srcIndex()
	if X.srcIdx or X.srcBuilding then return end
	X.srcBuilding = true
	X.job(function()
		local idx = {}
		local roots = { REP }
		-- (3.15: TSB-style games keep some templates in PlayerScripts.newreplication.Assets)
		pcall(function()
			local ps = LP:FindFirstChildOfClass("PlayerScripts")
			local nr = ps and ps:FindFirstChild("newreplication")
			local as = nr and nr:FindFirstChild("Assets")
			if as then roots[#roots + 1] = as end
		end)
		for _, root in ipairs(roots) do
			X.walk(root, function(d)
				if (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Attachment")) and not (LoggedRoot and d:IsDescendantOf(LoggedRoot)) then
					local k = d.Name .. "|" .. d.ClassName
					local l = idx[k]
					if not l then l = {} idx[k] = l end
					if #l < 60 then l[#l + 1] = d end
				end
			end)
		end
		X.srcIdx = idx
		X.srcBuilding = nil
	end)
end
function X.kids(i)
	local s = {}
	for _, c in pairs(i:GetChildren()) do
		local k = c.Name .. "|" .. c.ClassName
		s[k] = (s[k] or 0) + 1
	end
	return s
end
function X.noteAssets(f)
	if typeof(f) ~= "Instance" then return end
	table.insert(X.recentAssets, 1, { f, now() })
	while #X.recentAssets > 12 do table.remove(X.recentAssets) end
end
function X.srcOf(i, d)
	local idx = X.srcIdx
	if not idx then return end
	local l = idx[i.Name .. "|" .. i.ClassName]
	if not l or #l == 0 then return end
	local mine2 = X.kids(i)
	local mesh = d.hostMeshId and aid(d.hostMeshId)
	local scored = {}
	for _, c in pairs(l) do
		if c.Parent then
			local theirs, inter, uni = X.kids(c), 0, 0
			for k, n in pairs(mine2) do inter = inter + math.min(n, theirs[k] or 0) uni = uni + math.max(n, theirs[k] or 0) end
			for k, n in pairs(theirs) do if not mine2[k] then uni = uni + n end end
			local s = uni > 0 and inter / uni or 1
			if mesh and c:IsA("MeshPart") and aid(c.MeshId) == mesh then s = s + 0.5 end
			if d.size and c:IsA("BasePart") and (c.Size - d.size).Magnitude < 0.01 then s = s + 0.25 end
			for k, ra in pairs(X.recentAssets) do
				if now() - ra[2] < 4 and ra[1].Parent and c:IsDescendantOf(ra[1]) then s = s + (k == 1 and 2 or 1) break end
			end
			scored[#scored + 1] = { c, s }
		end
	end
	table.sort(scored, function(a, b) return a[2] > b[2] end)
	if not scored[1] then return end
	d.source = scored[1][1]:GetFullName()
	d.sourceScore = rd(scored[1][2], 2)
	local alt = {}
	for k = 2, math.min(#scored, 4) do
		if scored[1][2] - scored[k][2] < 0.05 then alt[#alt + 1] = scored[k][1]:GetFullName() end
	end
	if #alt > 0 then d.sourceAlt = alt end
end

-- the extra facts about one effect (called from process)
function X.tag36(i, d, own, born)
	if own and own ~= LP.Character and P:GetPlayerFromCharacter(own) == nil then
		local pl = P:FindFirstChild(own.Name)
		if isMe(own) or (pl and pl:IsA("Player")) then
			-- (a copy of a character: a body left behind, an after-image - not the character itself)
			d.copyOf = isMe(own) and "YOU" or own.Name
			if not X.copies[own] then
				X.copies[own] = true
				local pv = sf(function() return own:GetPivot() end)
				local l = pv and l2(pv)
				log("WORLD", nil, "☍ copy of " .. d.copyOf .. " '" .. own:GetFullName() .. "'" .. (l and (" at you " .. dw(l.Position)) or ""),
					{ kind = "copy", of = d.copyOf, path = own:GetFullName(), world = pv, offsetCF = l })
			end
		end
	end
	if X.pooled[i] then d.pooled = true X.pooled[i] = nil end
	local m = X.mapOf(i)
	if m then d.inMap = m.Name end
	if X.srcIdx then pcall(X.srcOf, i, d) else X.srcIndex() end
end

-- animated effect rigs (Hero's wings, Scatter's hand, True Evil's building / furniture): their animations
function X.fxAnim(i, ev, born)
	if X.fxRigs[i] or not (i:IsA("Model") or i:IsA("BasePart")) then return end
	if i:FindFirstChildOfClass("Humanoid") then return end
	local function hookA(an)
		if X.fxRigs[an] then return end
		X.fxRigs[an] = true
		local function one(tr, already)
			local a = tr.Animation
			local id = a and aid(a.AnimationId) or "?"
			local since = already and (tr.TimePosition / math.max(tr.Speed, 1e-3)) or 0
			ev.data.anims = ev.data.anims or {}
			table.insert(ev.data.anims, id)
			local pv = cfOf(i)
			local e2 = log("WORLD", ev.model, "▶ effect '" .. i.Name .. "' animation rbxassetid://" .. id,
				{ kind = "fxanim", effect = i.Name, effectAt = rd(born - (Rec.t0 or 0), 3), id = id, speed = rd(tr.Speed, 3), length = rd(tr.Length, 3), looped = tr.Looped,
					world = pv, offsetCF = pv and l2(pv), source = ev.data.source })
			if e2 and since > 0 then e2.t = e2.t - since end
			tr.Stopped:Once(function() if e2 then e2.data.played = rd(now() - e2.t, 3) end end)
		end
		cn(an.AnimationPlayed:Connect(g(function(tr) one(tr, false) end)))
		for _, tr in pairs(sf(function() return an:GetPlayingAnimationTracks() end) or {}) do pcall(one, tr, true) end
	end
	local found = false
	for _, x in pairs(i:GetDescendants()) do
		if x:IsA("Animator") then hookA(x) found = true end
	end
	X.fxRigs[i] = true
	-- (the Animator / controller is often added a moment later)
	local c
	c = i.DescendantAdded:Connect(g(function(x) if x:IsA("Animator") then hookA(x) end end))
	task.delay(found and 0.5 or 3, function() if c then c:Disconnect() end end)
end

-- maps: a model the game brings in (Hero's city: Workspace.ExtraMapCloneIn, filled from
-- ReplicatedStorage.Effects.Parts.ExtraMapCloneInSlow) - logged once, its plain parts not logged as effects
function X.mapOf(i)
	local n = i
	while n and n ~= workspace and n ~= game do
		if X.maps[n] then return n end
		n = n.Parent
	end
end
function X.addMap(m, why, src)
	if not m:IsDescendantOf(workspace) then return end
	X.maps[m] = true
	-- (3.9: once per recording - the same map can be used again in the next one)
	if X.mapsLogged[m] == Rec.count then return end
	X.mapsLogged[m] = Rec.count
	local pv = sf(function() return m:GetPivot() end)
	local ev = log("WORLD", nil, "▦ map '" .. m:GetFullName() .. "' (" .. why .. ")", { kind = "map", name = m.Name, path = m:GetFullName(), world = pv, why = why, source = src })
	if not ev then return end
	-- (how big it ends up: Hero fills it a few parts per frame)
	task.delay(5, function()
		if not m.Parent then return end
		local n, mn, mx = 0, nil, nil
		for _, x in pairs(m:GetDescendants()) do
			if x:IsA("BasePart") then
				n = n + 1
				local p = x.Position
				mn = mn and Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z)) or p
				mx = mx and Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z)) or p
			end
		end
		ev.data.parts, ev.data.min, ev.data.max = n, mn, mx
		ev.data.world = sf(function() return m:GetPivot() end) or ev.data.world
	end)
end
function X.mapPlain(i)
	if not X.mapOf(i) then return false end
	if i:IsA("Model") and (i:FindFirstChildWhichIsA("AnimationController", true) or i:FindFirstChildWhichIsA("Humanoid", true)) then return false end
	for _, x in pairs(i:GetDescendants()) do
		if VIS[x.ClassName] then return false end
	end
	return true
end
function X.onTop(c)
	if Rec.state == "idle" or not (c:IsA("Model") or c:IsA("Folder")) or c:FindFirstChildOfClass("Humanoid") then return end
	task.delay(0.6, function()
		if not c.Parent or X.maps[c] then return end
		local n = 0
		for _, x in pairs(c:GetDescendants()) do if x:IsA("BasePart") then n = n + 1 end end
		if n >= 40 then X.addMap(c, n .. " parts appeared at once") end
	end)
end

-- effects out of range when they appeared (you were teleported a moment later) - looked at again after a teleport
function X.farAdd(i, born)
	if #X.far < 300 then X.far[#X.far + 1] = { i, born } end
	-- (3.8: it may only be out of range until it's moved into place (welded on, positioned a frame later -
	-- Hero's setuppart, pools): looked at again a moment later)
	if X.lateTry[i] then return end
	X.lateTry[i] = true
	for _, dt in { 0.03, 0.1, 0.25, 0.5 } do
		task.delay(dt, function()
			if Rec.state ~= "recording" or FXSET[i] or not i.Parent then return end
			local p = posOf(i)
			if p and inR(p) then pcall(X.lateFx, i, born) end
		end)
	end
end
X.lateTry = setmetatable({}, { __mode = "k" })
function X.lateFx(i, born)
	if FXSET[i] or pend[i] then return end
	pend[i] = born
	X.measureAt[i] = now()
	if not pFlush then pFlush = true task.defer(g(flush)) end
end
function X.tele()
	local r = myRoot()
	if not r then X.lastRoot = nil return end
	local cf, t = r.CFrame, now()
	local last = X.lastRoot
	X.lastRoot = { cf, t }
	if Rec.state ~= "recording" or not last then return end
	local jump = (cf.Position - last[1].Position).Magnitude
	if jump > 60 and t - last[2] < 0.25 then
		log("WORLD", me(), "⇥ teleport " .. fn(jump, 0) .. " studs", { kind = "teleport", from = last[1], to = cf, distance = rd(jump, 2) })
		-- (what appeared just before, out of range of where you were: probably where you were going)
		local again = X.far
		X.far = {}
		for _, f in pairs(again) do
			if f[1].Parent and t - f[2] < 1.5 and not FXSET[f[1]] then
				pend[f[1]] = f[2]
				X.measureAt[f[1]] = t
			end
		end
		if next(pend) and not pFlush then pFlush = true task.defer(g(flush)) end
	end
	-- (old ones go)
	if #X.far > 0 and t - X.far[1][2] > 2 then
		local keep = {}
		for _, f in pairs(X.far) do if t - f[2] <= 2 then keep[#keep + 1] = f end end
		X.far = keep
	end
end

-- pooled parts: parked far away (Hero's PartCache keeps them at 1e9) and moved in when used - logged when they
-- come out of the pool, as a new effect
function X.isParked(p) return p.Magnitude > 1e5 end
function X.park(i)
	if X.parked[i] or X.nParked > 5000 then return end
	X.parked[i] = true
	X.nParked = X.nParked + 1
	local far = true
	cn(i:GetPropertyChangedSignal("CFrame"):Connect(function()
		if Rec.state == "idle" then far = X.isParked(i.Position) return end
		local f2 = X.isParked(i.Position)
		if far and not f2 and inR(i.Position) then
			X.pooled[i] = true
			FXSET[i] = nil
			pend[i] = now()
			if not pFlush then pFlush = true task.defer(g(flush)) end
		end
		far = f2
	end))
end
function X.scanParked()
	if X.parkScanned then return end
	X.parkScanned = true
	X.job(function()
		X.walk(workspace, function(d)
			if d:IsA("BasePart") and X.isParked(d.Position) then X.park(d) end
		end)
	end)
end

-- Hero's own calls (Remotes.RemoteEvent tables with a TBL, and "tproot"): written out in full; a cutscene
-- camera's keyframes are read from ReplicatedStorage.CustomCameraFolders, so it can be played back exactly
function X.camKeys(path)
	local f = REP:FindFirstChild("CustomCameraFolders")
	f = f and f:FindFirstChild(tostring(path))
	if not f then return nil end
	local o = {}
	for _, k in pairs(f:GetChildren()) do
		local v = k:FindFirstChild("Values")
		v = v and v:FindFirstChild("0")
		local n = tonumber(k.Name)
		if n and v and typeof(v.Value) == "CFrame" then o[#o + 1] = { n, v.Value } end
	end
	table.sort(o, function(a, b) return a[1] < b[1] end)
	return o
end
-- (3.15) TSB-style effect calls: ReplicatedStorage.Replication's tables from the server, and shared.repfire's from the
-- game itself (your own moves fire most of their effects locally) - { Effect / Type / effect = name, char = ..., ... }
X.TSBQUIET = { ["print"] = true, HiCheck = true, StepLog = true, MouseData = true, Notification = true, ["System Message"] = true,
	Coins = true, ["Team Marker"] = true, ["Enable Spectate"] = true, ["Vote Teleport"] = true, Winner = true, ["Music Transition"] = true,
	Preloadcosmic = true, FNFPreload = true, morerolloff = true, adjustgamma = true, fixtransparency = true, ["Set Core"] = true,
	UpdateBlock = true, RemoveBlock = true, RemoveAll = true, Cooldown = true, ResetCooldowns = true, ["Dash CD"] = true,
	PlayerGuiSfx = true, NoVolume = true, ChangeText = true, CanSkip = true, DestroyEmoteData = true, cameramax = true }
X.TSBWHO = { "Character", "character", "char", "Char", "Caster", "caster", "Owner", "owner", "User", "user", "Attacker", "attacker", "Player", "player" }
X.TSBVIC = { "Victim", "victim", "Target", "target", "hit", "Hit", "Enemy", "enemy", "Victims", "Targets", "Hits" }
function X.tsbCall(data, via)
	if Rec.state == "idle" or type(data) ~= "table" then return end
	local key, name = "Effect", rawget(data, "Effect")
	if name == nil then key, name = "Type", rawget(data, "Type") end
	if name == nil then key, name = "effect", rawget(data, "effect") end
	if name == nil then key = "?" end
	name = tostring(name or "?")
	local function charOf(v)
		if typeof(v) ~= "Instance" then return nil end
		if v:IsA("Player") then return v.Character end
		return chOf(v)
	end
	local who, whoKey = nil, nil
	for _, k in ipairs(X.TSBWHO) do
		local c = charOf(rawget(data, k))
		if c then who, whoKey = c, k break end
	end
	-- (no character in it: Dispatch runs it as yours)
	if not who then who = me() end
	local vics, seen = {}, {}
	local function addV(v, dd)
		if typeof(v) == "Instance" then
			local c = charOf(v)
			if c and c ~= who and not seen[c] then seen[c] = true vics[#vics + 1] = c end
		elseif type(v) == "table" and dd < 2 then
			for _, x in pairs(v) do addV(x, dd + 1) end
		end
	end
	for _, k in ipairs(X.TSBVIC) do addV(rawget(data, k), 0) end
	for _, v in pairs(data) do if typeof(v) == "Instance" then addV(v, 1) end end
	if who and who ~= me() and not inScope(who) then
		-- (someone else's, out of range - unless it's about you)
		local aboutMe = false
		for _, c in pairs(vics) do if c == me() then aboutMe = true end end
		if not aboutMe then return end
	end
	if who == me() then for _, c in pairs(vics) do markV(c, "effect") end end
	if Rec.state == "armed" and who == me() and C.StartOnFx and not X.TSBQUIET[name] then
		startRec("effect " .. name, "startup")
	end
	-- where its pieces come from: a template of that name in ReplicatedStorage.Resources (or newreplication.Assets)
	local assets
	pcall(function()
		local res = REP:FindFirstChild("Resources")
		assets = res and (res:FindFirstChild(name) or res:FindFirstChild((string.gsub(name, "%s", ""))))
		if not assets then
			local ps = LP:FindFirstChildOfClass("PlayerScripts")
			local nr = ps and ps:FindFirstChild("newreplication")
			local as = nr and nr:FindFirstChild("Assets")
			assets = as and as:FindFirstChild(name)
		end
		if assets and not (assets:IsA("Folder") or assets:IsA("Model") or assets:IsA("BasePart") or assets:IsA("Attachment")) then assets = nil end
	end)
	if assets then X.noteAssets(assets) end
	local keys = {}
	for k, v in pairs(data) do
		if k ~= key then keys[#keys + 1] = tostring(k) .. "=" .. ser(v) end
	end
	table.sort(keys)
	local vnames
	if #vics > 0 then
		vnames = {}
		for _, c in pairs(vics) do vnames[#vnames + 1] = wname(c) end
	end
	local d = { module = "Replication", func = name, key = key, via = via, whoKey = whoKey, args = data, n = 1, full = X.full(data),
		victims = vnames, assets = assets and sp(assets, 6) or nil }
	if assets and C.Templates and X.dumpTpl then
		d.templates = {}
		X.job(function() d.templates = X.dumpTpl(assets) end)
	end
	log("EFFECT", who, "▶ " .. name .. (via == "local" and "  (fired by the game here)" or "  (from the server)") ..
		(vnames and ("  → " .. table.concat(vnames, ", ")) or "") ..
		(#keys > 0 and ("  {" .. string.sub(table.concat(keys, ", "), 1, 300) .. "}") or "") ..
		(assets and ("  assets " .. sp(assets, 6)) or ""), d)
end
-- (3.17) HB: shared.RunEffectsMod (its own moves' effect calls, run here without the server) - wrapped, so they're seen
function X.hbLocal()
	task.spawn(function()
		local env = (typeof(getrenv) == "function" and sf(getrenv)) or nil
		local gs = (type(env) == "table" and type(env.shared) == "table" and env.shared) or shared
		local waited = 0
		while type(rawget(gs, "RunEffectsMod")) ~= "function" and waited < 90 do
			task.wait(0.5)
			waited = waited + 0.5
			if GENV.__MoveLogger ~= Self then return end
		end
		local orig = rawget(gs, "RunEffectsMod")
		if type(orig) ~= "function" or X.hbWrapped or GENV.__MoveLogger ~= Self then return end
		local function wrapped(...)
			if Rec.state ~= "idle" then
				local l = table.pack(...)
				X.fxVia = "local"
				local ok, e = pcall(fxCall, l, l.n)
				X.fxVia = nil
				if not ok and C.Debug then warn("[ML] RunEffectsMod: " .. tostring(e)) end
			end
			return orig(...)
		end
		X.hbWrapped = wrapped
		gs.RunEffectsMod = wrapped
		pcall(X.hbShaker)
		local prev = Self.tsbRestore
		Self.tsbRestore = function()
			if prev then pcall(prev) end
			if rawget(gs, "RunEffectsMod") == wrapped then gs.RunEffectsMod = orig end
		end
	end)
end
-- (3.18) HB's camera shaker (ReplicatedStorage.Modules.MauioCameraShaker): each Shake's own settings
function X.hbShaker()
	if X.mauWrapped then return end
	local mods = REP:FindFirstChild("Modules")
	local m = mods and mods:FindFirstChild("MauioCameraShaker")
	if not (m and m:IsA("ModuleScript")) then return end
	local ok, t = pcall(require, m)
	if not (ok and type(t) == "table" and type(t.Shake) == "function") then return end
	local orig = t.Shake
	local function w(p, ...)
		if Rec.state ~= "idle" then pcall(X.mauLog, p) end
		return orig(p, ...)
	end
	X.mauWrapped = w
	t.Shake = w
	local prev = Self.tsbRestore
	Self.tsbRestore = function()
		if prev then pcall(prev) end
		if t.Shake == w then t.Shake = orig end
	end
end
X.MAUDEF = { Length = 0.5, Intensity = 1, TweenSpeed = 0.1, AxisMultipliers = Vector3.new(1, 1, 1), FadeStyle = "outQuad",
	PositionStyle = "linear", TSFalloffPercent = 1, EndIntensity = 0 }
function X.mauLog(p)
	local s = {}
	for k, v in pairs(X.MAUDEF) do s[k] = v end
	if type(p) == "table" then
		for k, v in pairs(p) do if k ~= "TBL" then s[k] = v end end
	end
	X.mauLast = now()
	log("CAMERA", me(), "MauioShake  Length " .. fn(s.Length, 3) .. "  Intensity " .. fn(s.Intensity, 3) .. "  TweenSpeed " .. fn(s.TweenSpeed, 4) ..
		"  " .. tostring(s.FadeStyle) .. " / " .. tostring(s.PositionStyle), { kind = "mauio", s = s })
end
-- (3.17) HB's bindables (effects its own scripts fire here: LocalEvent, LocalRemoteEvent, EffectsStayClientBind ...)
X.hbinds = setmetatable({}, { __mode = "k" })
function X.hookBind(b)
	if X.hbinds[b] then return end
	X.hbinds[b] = true
	cn(b.Event:Connect(g(function(...)
		if Rec.state == "idle" then return end
		local l = table.pack(...)
		local first = l[1]
		if type(first) == "table" and first.TBL then return X.heroCall(l, l.n, b) end
		return X.stayCall(b, l, l.n, "local")
	end)))
end
-- (3.17) a named effect call ("EffectsStay", "LocalEvent" ... (name, args...)): who it's for, its victims, its args in full
X.STAYQUIET = { Footstep = true, FootstepB = true, UpdateLeaderboard = true }
function X.stayCall(src2, l, n, via)
	if Rec.state == "idle" then return end
	local name = l[1]
	local args = { table.unpack(l, 2, n) }
	if type(name) ~= "string" then
		name = "?"
		args = { table.unpack(l, 1, n) }
	end
	local who, vics, seen = nil, {}, {}
	local function look(v, dd)
		if typeof(v) == "Instance" then
			local c = v:IsA("Player") and v.Character or chOf(v)
			if c and not seen[c] then
				seen[c] = true
				if not who then who = c else vics[#vics + 1] = c end
			end
		elseif type(v) == "table" and dd < 2 then
			for _, x in pairs(v) do look(x, dd + 1) end
		end
	end
	for _, v in ipairs(args) do look(v, 0) end
	if not who then who = (via == "local") and me() or nil end
	if who and who ~= me() and not inScope(who) then
		local aboutMe = false
		for _, c in pairs(vics) do if c == me() then aboutMe = true end end
		if not aboutMe then return end
	end
	if who == me() then for _, c in pairs(vics) do markV(c, "effect") end end
	if Rec.state == "armed" and who == me() and C.StartOnFx and not X.STAYQUIET[name] and not X.STAYQUIET[src2.Name] then
		startRec("effect " .. src2.Name .. "." .. name, "startup")
	end
	local vnames
	if #vics > 0 then
		vnames = {}
		for _, c in pairs(vics) do vnames[#vnames + 1] = wname(c) end
	end
	local o = {}
	for i = 1, math.min(#args, 12) do o[#o + 1] = ser(args[i]) end
	local d = { module = src2.Name, func = name, via = via, args = args, n = #args, full = X.full(args), victims = vnames, stay = true }
	log("EFFECT", who, "▶ " .. src2.Name .. "." .. name .. (via == "local" and "  (fired by the game here)" or "  (from the server)") ..
		(vnames and ("  → " .. table.concat(vnames, ", ")) or "") .. (#o > 0 and ("  (" .. string.sub(table.concat(o, ", "), 1, 300) .. ")") or ""), d)
end
-- the game's own shared.repfire (what its scripts call for effects they fire themselves): wrapped, so those are seen too
function X.tsbLocal()
	task.spawn(function()
		local env = (typeof(getrenv) == "function" and sf(getrenv)) or nil
		local gs = (type(env) == "table" and type(env.shared) == "table" and env.shared) or shared
		local waited = 0
		while type(rawget(gs, "repfire")) ~= "function" and waited < 60 do
			task.wait(0.5)
			waited = waited + 0.5
			if GENV.__MoveLogger ~= Self then return end
		end
		local orig = rawget(gs, "repfire")
		if type(orig) ~= "function" or X.tsbWrapped or GENV.__MoveLogger ~= Self then return end
		local function wrapped(data, ...)
			if Rec.state ~= "idle" and type(data) == "table" then
				local ok, e = pcall(X.tsbCall, data, "local")
				if not ok and C.Debug then warn("[ML] repfire: " .. tostring(e)) end
			end
			return orig(data, ...)
		end
		X.tsbWrapped = wrapped
		gs.repfire = wrapped
		Self.tsbRestore = function()
			if rawget(gs, "repfire") == wrapped then gs.repfire = orig end
		end
	end)
end

-- (3.25) JSDD adapter ---------------------------------------------------------------------------------------------------
-- JSDD (and every game on the same framework - Jujutsu Shenanigans' LuaPlayer / Combat / Replication): the server's
-- self:FireReliableVFX(path, fn, ...) arrives on one of Remotes.Replication.Reliable's (or Unreliable's) remotes as
-- (path, fn, ...) and the client's Replication:FireEffect(path, fn, ...) requires Replication.VFX/<path> and calls
-- [fn](...). Both are logged as named EFFECT calls - module = the path, func = the function. Your own moves' local
-- effects call FireEffect directly (no remote): those are "local"; a call that came from a remote is logged once,
-- as "server". Movers: your Player.Remotes.Combat.Velocity (the Velocity settings table: Velocity / X / Y / Z,
-- MaxForce, RemoveTime, Controllable, Duration...) plus ClearVelocity / Pushback / TimesSpeed / DivideSpeed /
-- SetSpeed / Ragdoll / SmoothEvasive / UpdatePivotRealtime; grabs: Remotes.Grab (Set / SetOffset / SetBound / Detach
-- - the same GrabVictim our port uses); projectiles: Remotes.Projectile
X.JSDDMOVE = { Velocity = true, ClearVelocity = true, Pushback = true, TimesSpeed = true, DivideSpeed = true, SetSpeed = true,
	Ragdoll = true, SmoothEvasive = true, UpdatePivotRealtime = true, ApplyVelocity = true, RemoveVelocity = true }
X.JSDDQUIET = { UpdateAirState = true, UpdateJump = true, ResetJumpFatigue = true, UpdateInShiftlock = true, UpdateSpace = true,
	PositionUpdate = true, UnreliableMovementUpdate = true, NotifyServerRefresh = true, UpdateFriendsList = true }
X.jsddSrv = {}
X.jsddAttacks = {}
function X.jsddHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	local rm = REP:FindFirstChild("Remotes")
	local rp = rm and rm:FindFirstChild("Replication")
	local function fxRemote(re)
		if not (re:IsA("RemoteEvent") or re.ClassName == "UnreliableRemoteEvent") then return end
		GAME.remoteFn[re] = function(l, n)
			local path, fn = l[1], l[2]
			if type(path) ~= "string" then return X.pktLog("Replication." .. re.Parent.Name, { n = n, table.unpack(l, 1, n) }, "REMOTE", "") end
			X.jsddSrv[path .. "|" .. tostring(fn)] = now()
			local args = { n = math.max(0, n - 2) }
			for i = 3, n do args[i - 2] = l[i] end
			return X.namedFx(path, fn, args, "server")
		end
	end
	for _, folder in { "Reliable", "Unreliable" } do
		local f = rp and rp:FindFirstChild(folder)
		if f then
			for _, re in f:GetChildren() do fxRemote(re) end
			f.ChildAdded:Connect(fxRemote)
		end
	end
	-- (the rest: by name, under Combat / Grab / Projectile - movers as VELOCITY)
	local function named(re, prefix)
		if not (re:IsA("RemoteEvent") or re.ClassName == "UnreliableRemoteEvent") or GAME.remoteFn[re] then return end
		local nm = re.Name
		GAME.remoteFn[re] = function(l, n)
			if X.JSDDQUIET[nm] then return end
			if nm == "CreateAttack" and type(l[1]) == "string" then
				X.jsddAttacks[l[1]] = { name = l[1], key = l[2], dir = l[3], priority = l[4], props = l[5], at = now() }
			elseif nm == "RemoveAttack" and type(l[1]) == "string" then
				X.jsddAttacks[l[1]] = nil
			end
			return X.pktLog(nm, { n = n, table.unpack(l, 1, n) }, X.JSDDMOVE[nm] and "VELOCITY" or "REMOTE", prefix)
		end
		pcall(UI.hookRemote, re)
	end
	for _, sub in { "Combat", "Grab", "Projectile", "Effects" } do
		local f = rm and rm:FindFirstChild(sub)
		if f then
			for _, d in f:GetDescendants() do named(d, sub .. ".") end
			f.DescendantAdded:Connect(function(d) named(d, sub .. ".") end)
		end
	end
	-- (your own remotes: Player.Remotes - Combat.Velocity is how the server moves you)
	task.spawn(function()
		local pr = LP:WaitForChild("Remotes", 30)
		if not pr or GENV.__MoveLogger ~= Self then return end
		for _, d in pr:GetDescendants() do named(d, "Player.") end
		pr.DescendantAdded:Connect(function(d) named(d, "Player.") end)
	end)
	-- (the effects the game runs here itself: Replication.FireEffect is looked up on its class each call)
	task.spawn(function()
		local mod = REP:WaitForChild("Modules", 20)
		mod = mod and mod:WaitForChild("Player", 20)
		mod = mod and mod:WaitForChild("Replication", 20)
		if not mod or GENV.__MoveLogger ~= Self then return end
		local ok, M = pcall(require, mod)
		if not ok or type(M) ~= "table" or type(M.FireEffect) ~= "function" or X.jsddWrapped then return end
		local orig = M.FireEffect
		local function wrapped(selfR, path, fn, ...)
			if Rec.state ~= "idle" and type(path) == "string" then
				local a = table.pack(...)
				local key = path .. "|" .. tostring(fn)
				task.defer(function()
					-- (one that came on a remote: logged there, as the server's)
					local t = X.jsddSrv[key]
					if t and now() - t < 0.15 then return end
					local ok2, e = pcall(X.namedFx, path, fn, a, "local")
					if not ok2 and C.Debug then warn("[ML] jsdd FireEffect: " .. tostring(e)) end
				end)
			end
			return orig(selfR, path, fn, ...)
		end
		X.jsddWrapped = wrapped
		M.FireEffect = wrapped
		Self.jsddRestore = function() if M.FireEffect == wrapped then M.FireEffect = orig end end
	end)
end

-- (3.36) AUT adapter ----------------------------------------------------------------------------------------------------
-- A Universal Time: the server sends effects on Remotes.Output as ("FX", "Name" or "Module/Func", ...) and the client's
-- Output script calls ReplicatedModules.EffectsHandler.CallEffect(name, ...) (EffectsFolder/<...>/<Name> modules); your
-- own moves call CallEffect here too. The newer combat runs on BridgeNet2 (REP.BridgeNet2: every bridge name is an
-- attribute of identifierStorage) and ByteNet (ReplicatedRoot.Libraries.Networking.Packets: Cooldown / Projectile /
-- InputService / PingService) - both read here with the game's own libraries (a listener added; nothing replaced).
-- Moves: Knit's MoveInputController.FireInput(key) → MoveInputService.FireInput on the server.
X.AUTMOVE = { Knockback = true, StepVelocity = true, Ragdolled = true, RagdollEnded = true, Velocity = true, BodyMover = true }
X.AUTHIT = { HitSounds = true, HitAnimations = true, Stunned = true, StunEnded = true, Interrupted = true }
X.AUTQUIET = { Ping = true, PingService = true, SendUnreliable = true, ActiveChanged = false }
X.autSrv = {}
function X.autHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	local rm = REP:FindFirstChild("Remotes")
	local out = rm and rm:FindFirstChild("Output")
	if out then
		GAME.remoteFn[out] = function(l, n)
			local kind, nm = l[1], l[2]
			if kind == "FX" and type(nm) == "string" then
				X.autSrv[nm] = now()
				local args = { n = math.max(0, n - 2) }
				for i = 3, n do args[i - 2] = l[i] end
				local mod, fn = "Effect", nm
				local sl = string.find(nm, "/", 1, true)
				if sl then mod, fn = "Effect." .. string.sub(nm, 1, sl - 1), string.sub(nm, sl + 1) end
				return X.namedFx(mod, fn, args, "server")
			end
			return X.pktLog("Output." .. tostring(kind), { n = n, table.unpack(l, 1, n) }, "REMOTE", "")
		end
	end
	-- (the effects the game runs here itself: EffectsHandler.CallEffect - a table field, looked up each call)
	task.spawn(function()
		local m = REP:WaitForChild("ReplicatedModules", 20)
		m = m and m:WaitForChild("EffectsHandler", 20)
		if not m or GENV.__MoveLogger ~= Self then return end
		local ok, EH = pcall(require, m)
		if not ok or type(EH) ~= "table" or type(EH.CallEffect) ~= "function" or X.autWrapped then return end
		local orig = EH.CallEffect
		local function wrapped(name, ...)
			if Rec.state ~= "idle" and type(name) == "string" then
				local a = table.pack(...)
				task.defer(function()
					-- (one the Output remote just brought: logged there, as the server's - "A/B" arrives as ("A", "B", ...))
					local t = X.autSrv[name]
					if not t and type(a[1]) == "string" then t = X.autSrv[name .. "/" .. a[1]] end
					if t and now() - t < 0.15 then return end
					local ok2, e = pcall(X.namedFx, "Effect", name, a, "local")
					if not ok2 and C.Debug then warn("[ML] aut CallEffect: " .. tostring(e)) end
				end)
			end
			return orig(name, ...)
		end
		X.autWrapped = wrapped
		EH.CallEffect = wrapped
		Self.autRestore = function() if EH.CallEffect == wrapped then EH.CallEffect = orig end end
	end)
	-- (BridgeNet2: a listener on every bridge the server registered - decoded by the game's own library)
	task.spawn(function()
		local root = REP:WaitForChild("ReplicatedRoot", 20)
		local lib = root and root:FindFirstChild("Libraries")
		lib = lib and lib:FindFirstChild("Networking")
		local bnm = lib and lib:FindFirstChild("BridgeNet2")
		local rmods = REP:FindFirstChild("ReplicatedModules")
		bnm = bnm or (rmods and rmods:FindFirstChild("BridgeNet2"))
		local store = REP:FindFirstChild("BridgeNet2")
		store = store and store:FindFirstChild("identifierStorage")
		if not bnm or GENV.__MoveLogger ~= Self then return end
		local ok, BN = pcall(require, bnm)
		if not ok or type(BN) ~= "table" or type(BN.ReferenceBridge) ~= "function" then return end
		local seen = {}
		local conns = {}
		local function bridge(nm)
			if type(nm) ~= "string" or seen[nm] or GENV.__MoveLogger ~= Self then return end
			seen[nm] = true
			task.spawn(function()
				local ok2, br = pcall(BN.ReferenceBridge, nm)
				if not ok2 or type(br) ~= "table" or type(br.Connect) ~= "function" then return end
				local ok3, c = pcall(function()
					return br:Connect(function(...)
						if Rec.state == "idle" or X.AUTQUIET[nm] then return end
						local a = table.pack(...)
						local cat = X.AUTMOVE[nm] and "VELOCITY" or (X.AUTHIT[nm] and "HIT" or "REMOTE")
						if nm == "CallReplication" then
							-- (the new move system's effects: replicated calls by name)
							local d = a[1]
							local fn = type(d) == "table" and (d.Name or d.Function or d[1]) or d
							return X.namedFx("CallReplication", tostring(fn or "?"), a, "server")
						end
						return X.pktLog(nm, a, cat, "Bridge.")
					end)
				end)
				if ok3 and c then conns[#conns + 1] = c end
			end)
		end
		for _, nm in { "CallReplication", "Stunned", "StunEnded", "StepVelocity", "Ragdolled", "RagdollEnded", "MoveInput", "Knockback",
			"Interrupted", "ActiveChanged", "HitSounds", "HitAnimations" } do bridge(nm) end
		if store then
			for k in pairs(store:GetAttributes()) do bridge(k) end
			store.AttributeChanged:Connect(function(k) bridge(k) end)
		end
		Self.autBridgeRestore = function()
			for _, c in conns do pcall(function() if c.Disconnect then c:Disconnect() elseif typeof(c) == "RBXScriptConnection" then c:Disconnect() end end) end
		end
		-- (the raw bridge remote's own tables: read above, by name - not logged twice)
		local bf = REP:FindFirstChild("BridgeNet2")
		for _, r in bf and bf:GetChildren() or {} do
			if r:IsA("RemoteEvent") then GAME.remoteFn[r] = function() end end
		end
	end)
	-- (ByteNet: each packet's listen - the game's own reader)
	task.spawn(function()
		local root = REP:WaitForChild("ReplicatedRoot", 20)
		local pk = root and root:FindFirstChild("Libraries")
		pk = pk and pk:FindFirstChild("Networking")
		pk = pk and pk:FindFirstChild("Packets")
		if not pk or GENV.__MoveLogger ~= Self then return end
		local anyP = false
		for _, m in pk:GetChildren() do
			if m:IsA("ModuleScript") then
				local ok, ns = pcall(require, m)
				if ok and type(ns) == "table" then
					for pname, p in pairs(ns) do
						if type(p) == "table" and type(rawget(p, "listen")) == "function" and not X.AUTQUIET[pname] and not X.AUTQUIET[m.Name] then
							anyP = true
							pcall(p.listen, function(...)
								if Rec.state == "idle" then return end
								local a = table.pack(...)
								X.pktLog(m.Name .. "." .. tostring(pname), a, "REMOTE", "ByteNet.")
							end)
						end
					end
				end
			end
		end
		if anyP then
			for _, n in { "ByteNetReliable", "ByteNetUnreliable" } do
				local r = REP:FindFirstChild(n)
				if r then GAME.remoteFn[r] = function() end end
			end
		end
	end)
	-- (your presses: Knit's MoveInputController.FireInput(key) - the key, and the move it resolved to)
	task.spawn(function()
		local cc = REP:WaitForChild("ClientControllers", 20)
		local mic = cc and cc:WaitForChild("MoveInputController", 20)
		if not mic or GENV.__MoveLogger ~= Self then return end
		local ok, MI = pcall(require, mic)
		if not ok or type(MI) ~= "table" or type(MI.FireInput) ~= "function" or X.autInWrapped then return end
		X.autMIC = MI
		local orig = MI.FireInput
		local function wrapped(selfM, key, ...)
			if type(key) == "string" and Rec.state ~= "idle" then
				local mv = nil
				pcall(function()
					local ms = selfM:GetMoveset()
					if ms and type(ms.Moves) == "table" then mv = ms.Moves[key] end
					if not mv then
						for nm, info in selfM:GetEquippedMoves() do
							if type(info) == "table" and info.Keybind == string.upper(key) then mv = nm break end
						end
					end
				end)
				pcall(log, "INPUT", me(), "⇢ you pressed " .. key .. (mv and ("  (" .. tostring(mv) .. ")") or ""), { key = key, move = mv })
				if Rec.state == "armed" and C.StartOnRemote and mv and not string.find(key, "^END%-") then startRec("move " .. tostring(mv), "startup") end
			end
			return orig(selfM, key, ...)
		end
		X.autInWrapped = wrapped
		MI.FireInput = wrapped
		Self.autInRestore = function() if MI.FireInput == wrapped then MI.FireInput = orig end end
	end)
end

-- (3.36) DCYF adapter ---------------------------------------------------------------------------------------------------
-- Everything it sends rides Warp (Modules.Warp): one Reliable / Unreliable / Request remote, each message
-- (identifier buffer, data buffer, instances). The identifier is one byte; Warp.Index.Event.Reliable carries its name as
-- an attribute ("7" = "Replicate"); the data is read with Warp's own Buffer.read. By name:
--   Replicate        (effect name, data) → ReplicatedFirst.Replication's modules: Counters/<Name> (data = {attacker,
--                    victim}: the counter cutscene's VFX on its animations' markers), WallCombos, Skills, Other...
--   SoundReplicator  (mode, data): 2 = play {volume, id, max, min, key, parent, synced animation id, character}
--   Cutscene         the camera rig (ReplicatedStorage.CamRigs + Cutscenes/<Name> FOV curve)
--   Ragdoll / Hitbox / StartCounter (yours)
X.DCYFMOVE = { Ragdoll = true, TweenEvent = true }
X.DCYFQUIET = {}
function X.dcyfHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	local mds = REP:FindFirstChild("Modules")
	local warp = mds and mds:FindFirstChild("Warp")
	local idx = warp and warp:FindFirstChild("Index")
	local ev = idx and idx:FindFirstChild("Event")
	local util = idx and idx:FindFirstChild("Util")
	local okB, Buf = false, nil
	if util and util:FindFirstChild("Buffer") then okB, Buf = pcall(require, util.Buffer) end
	local rel = ev and ev:FindFirstChild("Reliable")
	local function nameOf(idb)
		local id = nil
		if typeof(idb) == "buffer" then
			local okc, str = pcall(buffer.tostring, idb)
			if okc and type(str) == "string" and #str >= 1 then id = string.byte(str, 1) end
		end
		if not id then return nil end
		local nm = rel and rel:GetAttribute(tostring(id))
		return type(nm) == "string" and nm or ("#" .. id)
	end
	local function decode(l)
		if not (okB and type(Buf) == "table" and type(Buf.read) == "function") then return nil end
		if typeof(l[2]) ~= "buffer" then return nil end
		local ok, t = pcall(Buf.read, l[2], l[3])
		if ok and type(t) == "table" then return t end
		return nil
	end
	X.dcyfName, X.dcyfDecode = nameOf, decode
	local function onMsg(nm, a)
		if X.DCYFQUIET[nm] then return end
		if nm == "Replicate" and type(a[1]) == "string" then
			local args = { n = math.max(0, (a.n or #a) - 1) }
			for i = 2, (a.n or #a) do args[i - 1] = a[i] end
			-- (which folder: Counters / WallCombos / Skills / Other...)
			local grp = "Replication"
			pcall(function()
				local rf = game:GetService("ReplicatedFirst"):FindFirstChild("Replication")
				local mod = rf and rf:FindFirstChild(a[1], true)
				if mod and mod.Parent and mod.Parent ~= rf then grp = "Replication." .. mod.Parent.Name end
			end)
			return X.namedFx(grp, a[1], args, "server")
		end
		if nm == "SoundReplicator" then
			local d = a[2]
			if a[1] == 2 and type(d) == "table" then
				local who = typeof(d[8]) == "Instance" and d[8] or (typeof(d[6]) == "Instance" and chOf(d[6])) or nil
				pcall(log, "SOUND", who or me(), "♪ " .. tostring(d[2]) .. "  vol " .. tostring(d[1]) .. (d[7] and ("  synced to anim " .. tostring(d[7])) or ""),
					{ id = d[2], volume = d[1], max = d[3], min = d[4], key = d[5], parent = d[6] and sp(d[6], 4) or nil, syncAnim = d[7], via = "SoundReplicator" })
				return
			end
		end
		local cat = X.DCYFMOVE[nm] and "VELOCITY" or (nm == "Cutscene" and "CAMERA" or (nm == "Hitbox" and "HIT" or "REMOTE"))
		return X.pktLog(nm, a, cat, "Warp.")
	end
	for _, n in { "Reliable", "Unreliable" } do
		local r = ev and ev:FindFirstChild(n)
		if r then
			GAME.remoteFn[r] = function(l, n2)
				local nm = nameOf(l[1])
				local t = decode(l)
				if not nm or not t then return X.pktLog("Warp." .. n, { n = n2, table.unpack(l, 1, n2) }, "REMOTE", "") end
				t.n = t.n or #t
				return onMsg(nm, t)
			end
		end
	end
	local rq = ev and ev:FindFirstChild("Request")
	if rq then
		GAME.remoteFn[rq] = function(l, n2)
			local nm = nameOf(l[1]) or "?"
			return X.pktLog("Request." .. nm, { n = n2 - 1, table.unpack(l, 2, n2) }, "REMOTE", "Warp.")
		end
	end
	-- (the rest: Events.* plain remotes - Skill / SetCounter / TweenEvent / Taunt... by name)
	local evf = REP:FindFirstChild("Events")
	if evf then
		for _, re in evf:GetChildren() do
			if (re:IsA("RemoteEvent") or re.ClassName == "UnreliableRemoteEvent") and not GAME.remoteFn[re] then
				local nm = re.Name
				GAME.remoteFn[re] = function(l, n2)
					return X.pktLog(nm, { n = n2, table.unpack(l, 1, n2) }, X.DCYFMOVE[nm] and "VELOCITY" or "REMOTE", "Events.")
				end
			end
		end
	end
	-- (what you send through Warp: Reliable:FireServer(id, data) - named + read too, when Precise's send hook is on)
	GAME.dcyfOut = { rel = rel, unrel = ev and ev:FindFirstChild("Unreliable") }
end

-- (3.26) PRECISE (Myotherbg / TSB adapter) -----------------------------------------------------------------------------
-- What that game's server does to bodies, exactly, frame by frame - its server scripts (MoveModules) move people with
-- BodyPositions / BodyGyros / BodyVelocities made on their roots, anchor roots for cutscenes, set collision groups,
-- ask your screen for your camera (getCameraCFrame) - none of which the plain recording had precisely:
--   Movers   every mover on you / anyone in scope: class, the part it's on, EVERY property (Position / Velocity /
--            CFrame / MaxForce / MaxTorque / P / D / Responsiveness / Mode ...) when it appeared and each change after,
--            its target relative to you, to where you started, to the body it's on, and to YOUR height (Position.Y -
--            your root's Y: The Final Hunt's "+90"), how long it lasted, and the body's own path while it was on
--   Bodies   your root and every victim's, every frame: position / velocity from where you started, facing, anchored,
--            collision group, PlatformStand / AutoRotate - and jumps (a CFrame set: teleports)
--   Anchors / Groups   each root's Anchored / CollisionGroup change, when
--   Invokes  the server asking your screen something (RemoteFunction OnClientInvoke - getCameraCFrame): what it got
--   AnimClock  every effect call / damage / mover / state change at the time INSIDE the attack animation playing then
--            (your animation markers' clock: "slam at 0.994 into 12467789963") - and the marker that came just before
X.PR = { on = false }
do
	local PR = X.PR
	-- (3.33: every game - it was Myo's only)
	local function enabled() return C.Precise ~= false end
	PR.enabled = enabled
	local PROPS = {
		BodyPosition = { "Position", "MaxForce", "P", "D" },
		BodyGyro = { "CFrame", "MaxTorque", "P", "D" },
		BodyVelocity = { "Velocity", "MaxForce", "P" },
		BodyAngularVelocity = { "AngularVelocity", "MaxTorque", "P" },
		BodyForce = { "Force" },
		BodyThrust = { "Force", "Location" },
		LinearVelocity = { "VectorVelocity", "LineVelocity", "PlaneVelocity", "RelativeTo", "VelocityConstraintMode", "MaxForce", "ForceLimitMode", "ForceLimitsEnabled" },
		AlignPosition = { "Position", "Mode", "MaxForce", "MaxVelocity", "Responsiveness", "RigidityEnabled", "ApplyAtCenterOfMass", "ReactionForceEnabled" },
		AlignOrientation = { "CFrame", "Mode", "MaxTorque", "MaxAngularVelocity", "Responsiveness", "RigidityEnabled", "PrimaryAxisOnly" },
		VectorForce = { "Force", "RelativeTo", "ApplyAtCenterOfMass" },
		AngularVelocity = { "AngularVelocity", "MaxTorque", "RelativeTo" },
		Torque = { "Torque", "RelativeTo" },
	}
	PR.PROPS = PROPS
	local function rel(t) return rd(t - (PR.t0 or now()), 3) end
	local function startCF() return PR.startCF or (myRoot() and myRoot().CFrame) or CFrame.new() end
	local function who(m) if not m then return "?" end if isMe(m) then return "YOU" end return m.Name end
	local function val(v)
		local ok, s = pcall(X.full, v)
		return ok and s or tostring(v)
	end
	-- (a mover's host: the part it's on / its Attachment0's part)
	local function hostOf(m)
		local p = m.Parent
		if p and p:IsA("Attachment") then p = p.Parent end
		local a0 = gp(m, "Attachment0")
		if a0 and a0.Parent then p = a0.Parent end
		return p
	end
	local function snapProps(m)
		local o = {}
		for _, k in PROPS[m.ClassName] or {} do
			local v = gp(m, k)
			if v ~= nil then o[k] = v end
		end
		return o
	end
	-- (where a target is, relative to everything that matters)
	local function targets(m, o)
		local x = {}
		local mr = myRoot()
		local host = hostOf(m)
		local pos = o.Position
		if typeof(pos) == "Vector3" then
			x.FromStart = startCF():PointToObjectSpace(pos)
			if mr then
				x.FromYou = mr.CFrame:PointToObjectSpace(pos)
				x.AboveYourY = rd(pos.Y - mr.Position.Y, 3)
			end
			if host and host:IsA("BasePart") then x.FromHost = pos - host.Position end
		end
		local vel = o.Velocity or o.VectorVelocity
		if typeof(vel) == "Vector3" then
			if o.RelativeTo == nil or o.RelativeTo == Enum.ActuatorRelativeTo.World then
				x.VelFromStart = startCF():VectorToObjectSpace(vel)
				if mr then x.VelLocalToYou = mr.CFrame:VectorToObjectSpace(vel) end
				if host and host:IsA("BasePart") then x.VelLocalToHost = host.CFrame:VectorToObjectSpace(vel) end
			end
		end
		local cf = o.CFrame
		if typeof(cf) == "CFrame" then
			local lk = cf.LookVector
			x.FacingYaw = rd(math.deg(math.atan2(-lk.X, -lk.Z)), 2)
			if mr then x.RotFromYou = mr.CFrame:ToObjectSpace(CFrame.new(mr.Position) * cf.Rotation) end
		end
		return x
	end
	local function scope(c) return c and (isMe(c) or inScope(c)) end
	local function onMover(m)
		if not PR.on or not PROPS[m.ClassName] or PR.seenM[m] then return end
		local host = hostOf(m)
		local c = host and chOf(host) or chOf(m)
		if not scope(c) then return end
		PR.seenM[m] = true
		local o = snapProps(m)
		local e = { at = rel(now()), who = who(c), class = m.ClassName, name = m.Name, host = host and host.Name or "?", props = o, t = targets(m, o),
			changes = {}, path = {}, model = c, part = host }
		local hr = host and host:IsA("BasePart") and host or rootOf(c)
		if hr then e.hostStart = startCF():ToObjectSpace(hr.CFrame) end
		table.insert(PR.movers, e)
		PR.live[m] = e
		for _, k in PROPS[m.ClassName] do
			pcall(function()
				PR.conns[#PR.conns + 1] = m:GetPropertyChangedSignal(k):Connect(function()
					if not PR.on then return end
					local v = gp(m, k)
					local ch = { at = rel(now()), prop = k, value = v }
					if k == "Position" or k == "Velocity" or k == "VectorVelocity" or k == "CFrame" then ch.t = targets(m, { [k] = v, RelativeTo = gp(m, "RelativeTo") }) end
					table.insert(e.changes, ch)
				end)
			end)
		end
		PR.conns[#PR.conns + 1] = m.AncestryChanged:Connect(function(_, p)
			if p == nil and PR.live[m] then
				PR.live[m] = nil
				e.removedAt = rel(now())
				e.lasted = rd(e.removedAt - e.at, 3)
			end
		end)
	end
	PR.onMover = onMover
	-- (3.33) what the executor hook saw while recording: the game's queries, its animation calls, impulses
	local function filterOf(p)
		if typeof(p) ~= "RaycastParams" and typeof(p) ~= "OverlapParams" then return nil end
		local o = { type = p.FilterType.Name }
		local ok, list = pcall(function() return p.FilterDescendantsInstances end)
		if ok and type(list) == "table" then
			o.n = #list
			local names = {}
			for i2 = 1, math.min(#list, 4) do
				local x = list[i2]
				names[#names + 1] = typeof(x) == "Instance" and (isMe(x) and "YOU" or x.Name) or "?"
			end
			o.list = table.concat(names, ", ")
		end
		pcall(function() o.group = p.CollisionGroup end)
		pcall(function() if p.MaxParts and p.MaxParts > 0 then o.maxParts = p.MaxParts end end)
		pcall(function() if p.RespectCanCollide then o.respectCanCollide = true end end)
		pcall(function() if p.IgnoreWater then o.ignoreWater = true end end)
		return o
	end
	local function hitName(x)
		if typeof(x) ~= "Instance" then return "?" end
		local c = chOf(x)
		if c then return (isMe(c) and "YOU" or c.Name) .. "." .. x.Name end
		return sp(x, 3)
	end
	function PR.hk(kind, inst, a, b, t, into, atFn)
		into = into or PR
		local at = (atFn or rel)(t or now())
		local mr = myRoot()
		local mcf = mr and mr.CFrame
		local scf = startCF()
		if kind == "Query" then
			if #into.queries >= 3000 then return end
			local m, r, scr = b[1], b[2], b[3]
			local q = { at = at, m = m, script = scr and sf(function() return sp(scr, 5) end) or nil }
			local function pos(v) if mcf then q.fromYou = mcf:PointToObjectSpace(v) end q.fromStart = scf:PointToObjectSpace(v) end
			local function cfr(v) if mcf then q.cfYou = mcf:ToObjectSpace(v) end q.cfStart = scf:ToObjectSpace(v) end
			local function dir(v) if mcf then q.dirYou = mcf:VectorToObjectSpace(v) end q.len = rd(v.Magnitude, 3) end
			if m == "Raycast" then
				if typeof(a[1]) == "Vector3" then pos(a[1]) end
				if typeof(a[2]) == "Vector3" then dir(a[2]) end
				q.filter = filterOf(a[3])
			elseif m == "Blockcast" then
				if typeof(a[1]) == "CFrame" then cfr(a[1]) end
				q.size = a[2]
				if typeof(a[3]) == "Vector3" then dir(a[3]) end
				q.filter = filterOf(a[4])
			elseif m == "Spherecast" then
				if typeof(a[1]) == "Vector3" then pos(a[1]) end
				q.radius = a[2]
				if typeof(a[3]) == "Vector3" then dir(a[3]) end
				q.filter = filterOf(a[4])
			elseif m == "Shapecast" then
				local part = a[1]
				if typeof(part) == "Instance" and part:IsA("BasePart") then cfr(part.CFrame) q.size = part.Size q.shape = part.ClassName end
				if typeof(a[2]) == "Vector3" then dir(a[2]) end
				q.filter = filterOf(a[3])
			elseif m == "GetPartBoundsInBox" then
				if typeof(a[1]) == "CFrame" then cfr(a[1]) end
				q.size = a[2]
				q.filter = filterOf(a[3])
			elseif m == "GetPartBoundsInRadius" then
				if typeof(a[1]) == "Vector3" then pos(a[1]) end
				q.radius = a[2]
				q.filter = filterOf(a[3])
			elseif m == "GetPartsInPart" then
				local part = a[1]
				if typeof(part) == "Instance" and part:IsA("BasePart") then
					cfr(part.CFrame) q.size = part.Size q.shape = part.ClassName
					pcall(function() if part:IsA("Part") then q.partShape = part.Shape.Name end end)
				end
				q.filter = filterOf(a[2])
			end
			-- (what it found: characters first)
			if typeof(r) == "RaycastResult" then
				q.hit = hitName(r.Instance)
				if mcf then q.hitFromYou = mcf:PointToObjectSpace(r.Position) end
				q.hitDist = rd(r.Distance, 3)
				q.material = r.Material.Name
			elseif type(r) == "table" then
				q.found = #r
				local chars, seen = {}, {}
				for _, x in r do
					local c = typeof(x) == "Instance" and chOf(x)
					if c and not seen[c] then seen[c] = true chars[#chars + 1] = isMe(c) and "YOU" or c.Name end
					if #chars >= 6 then break end
				end
				if #chars > 0 then q.chars = table.concat(chars, ", ") end
			end
			table.insert(into.queries, q)
		elseif kind == "Track" then
			if #into.tcalls >= 2500 then return end
			local tr = inst
			local id = sf(function() return aid(tr.Animation and tr.Animation.AnimationId) end)
			local argl = {}
			for i2 = 1, (a.n or #a) do argl[#argl + 1] = typeof(a[i2]) == "number" and fn(a[i2], 3) or tostring(a[i2]) end
			table.insert(into.tcalls, { at = at, m = b, id = id or "?", args = table.concat(argl, ", "), tp = sf(function() return rd(tr.TimePosition, 3) end),
				speed = sf(function() return rd(tr.Speed, 3) end), len = sf(function() return rd(tr.Length, 3) end) })
		elseif kind == "Pivot" then
			into.pivots = into.pivots or {}
			if #into.pivots >= 3000 or typeof(a) ~= "CFrame" then return end
			local c = chOf(inst)
			local isChar = c ~= nil and (c == inst or inst:IsDescendantOf(c))
			if isChar and not (isMe(c) or inScope(c)) then return end
			local fx = not isChar and GAME.fxFolder and inst:IsDescendantOf(GAME.fxFolder)
			if not isChar and not fx then return end
			table.insert(into.pivots, { at = at, m = b, who = isChar and who(c) or nil, name = inst.Name, fx = fx or nil,
				cfYou = mcf and mcf:ToObjectSpace(a) or nil, cfStart = scf:ToObjectSpace(a) })
		elseif kind == "Sent" then
			into.sent = into.sent or {}
			into.sentLast = into.sentLast or {}
			if #into.sent >= 1500 then return end
			local nm = sf(function() return sp(inst, 4) end) or "?"
			local tt = t or now()
			-- (a remote sent every frame - movement / mouse sync - kept 5 a second)
			local L = into.sentLast[nm]
			if L and tt - L < 0.2 then into.sentSkipped = (into.sentSkipped or 0) + 1 return end
			into.sentLast[nm] = tt
			local o = {}
			for i2 = 1, math.min(a.n or #a, 10) do o[#o + 1] = ser(a[i2]) end
			local txt = table.concat(o, ", ")
			table.insert(into.sent, { at = at, m = b, name = nm, args = #txt > 400 and (string.sub(txt, 1, 400) .. "…") or txt })
		elseif kind == "Impulse" then
			if #into.impulses >= 800 then return end
			local part = inst
			local c = chOf(part)
			local v = a[1]
			local e = { at = at, m = b, who = c and who(c) or sp(part, 3), part = part.Name }
			if typeof(v) == "Vector3" then
				e.world = v
				e.fromStart = scf:VectorToObjectSpace(v)
				local rr = c and rootOf(c)
				if rr then e.localToBody = rr.CFrame:VectorToObjectSpace(v) end
				local ok, mass = pcall(function() return part.AssemblyMass end)
				if ok and mass and mass > 0 then e.mass = rd(mass, 3) e.dv = rd(v.Magnitude / mass, 3) end
			end
			table.insert(into.impulses, e)
		end
	end
	-- (the server asking your screen: every RemoteFunction's OnClientInvoke, wrapped where the executor lets us read it)
	PR.wrappedRF = setmetatable({}, { __mode = "k" })
	function PR.wrapInvokes()
		if typeof(getcallbackvalue) ~= "function" then return end
		local function wrap(rf)
			if not rf:IsA("RemoteFunction") or PR.wrappedRF[rf] then return end
			local ok, cb = pcall(getcallbackvalue, rf, "OnClientInvoke")
			if not ok or type(cb) ~= "function" then return end
			PR.wrappedRF[rf] = cb
			local function w(...)
				local args = table.pack(...)
				local r = table.pack(cb(...))
				if PR.on then
					pcall(function()
						local mr = myRoot()
						local out = {}
						for i = 1, r.n do
							local v = r[i]
							local d = { value = v }
							if typeof(v) == "CFrame" then
								d.fromStart = startCF():ToObjectSpace(v)
								if mr then d.fromYou = mr.CFrame:ToObjectSpace(v) end
								local lk = v.LookVector
								d.lookFromStart = startCF():VectorToObjectSpace(lk)
							end
							out[i] = d
						end
						table.insert(PR.invokes, { at = rel(now()), name = rf.Name, path = sp(rf, 4), args = args, results = out })
					end)
				end
				return table.unpack(r, 1, r.n)
			end
			pcall(function() rf.OnClientInvoke = w end)
		end
		for _, d in REP:GetDescendants() do pcall(wrap, d) end
		REP.DescendantAdded:Connect(function(d) task.defer(function() pcall(wrap, d) end) end)
	end
	-- (every frame: your root, every victim's)
	local function bodies()
		local o = {}
		local mc = me()
		if mc then o[#o + 1] = mc end
		for m in pairs(Rec.victims or {}) do
			if typeof(m) == "Instance" and m ~= mc and m.Parent and #o < 6 then o[#o + 1] = m end
		end
		return o
	end
	local HUMP = { "WalkSpeed", "JumpPower", "JumpHeight", "HipHeight", "Sit", "MaxHealth", "UseJumpPower", "EvaluateStateMachine", "RequiresNeck", "CameraOffset" }
	function PR.frame()
		if not PR.on then return end
		local t = rel(now())
		local scf = startCF()
		for _, m in bodies() do
			local r = rootOf(m)
			if r then
				local nm = who(m)
				local B = PR.bodies[nm]
				if not B then B = { frames = {}, last = nil } PR.bodies[nm] = B end
				local h = m:FindFirstChildOfClass("Humanoid")
				local pos = scf:PointToObjectSpace(r.Position)
				local vel = scf:VectorToObjectSpace(r.AssemblyLinearVelocity)
				local lk = scf:VectorToObjectSpace(r.CFrame.LookVector)
				local f = { t = t, p = pos, v = vel, yaw = rd(math.deg(math.atan2(-lk.X, -lk.Z)), 1), a = r.Anchored, g = r.CollisionGroup,
					ps = h and h.PlatformStand or nil, ar = h and h.AutoRotate or nil, st = h and h:GetState().Name or nil }
				-- (3.34) anyone else: where they are from YOUR root this frame, and which way they face from yours (grabs / holds)
				local mr2 = nm ~= "YOU" and myRoot() or nil
				if mr2 then
					local rc = mr2.CFrame:ToObjectSpace(r.CFrame)
					local rl = rc.LookVector
					f.rp, f.ry = rc.Position, rd(math.deg(math.atan2(-rl.X, -rl.Z)), 1)
				end
				local L = B.last
				-- (a jump between frames faster than it was moving: set there - a teleport)
				if L and L.p and (pos - L.p).Magnitude > math.max(8, (L.v.Magnitude + vel.Magnitude) * 0.5 * math.max(t - L.t, 1 / 60) * 3) then
					table.insert(PR.jumps, { at = t, who = nm, from = L.p, to = pos, dist = rd((pos - L.p).Magnitude, 2) })
				end
				-- (3.33) a kick: its velocity changed a lot in one frame (an impulse / velocity set - knockbacks the server sets)
				if L and L.v and t - L.t < 0.1 then
					local dv = vel - L.v
					if dv.Magnitude > 25 and #PR.kicks < 600 then
						table.insert(PR.kicks, { at = t, who = nm, dv = dv, dvLocal = r.CFrame:VectorToObjectSpace(scf:VectorToWorldSpace(dv)), speed = rd(vel.Magnitude, 2) })
					end
				end
				-- (3.33) its humanoid's settings as they change
				if h then
					local HS = PR.hstate[nm]
					if not HS then HS = {} PR.hstate[nm] = HS end
					for _, k in HUMP do
						local hv = gp(h, k)
						if hv ~= nil and HS[k] ~= hv then
							if HS[k] ~= nil and #PR.hums < 2000 then table.insert(PR.hums, { at = t, who = nm, prop = k, value = hv, was = HS[k] }) end
							HS[k] = hv
						end
					end
				end
				if L and L.a ~= f.a then table.insert(PR.anchors, { at = t, who = nm, anchored = f.a }) end
				if L and L.g ~= f.g then table.insert(PR.groups, { at = t, who = nm, from = L.g, to = f.g }) end
				if L and L.ar ~= f.ar then table.insert(PR.groups, { at = t, who = nm, autoRotate = f.ar }) end
				B.last = f
				local fr = B.frames
				fr[#fr + 1] = f
				if #fr > 3600 then table.remove(fr, 1) end
			end
		end
		-- (3.33) the camera: from your root and from the start, its FOV - when it moves
		local cm = workspace.CurrentCamera
		local mr = myRoot()
		if cm and #PR.cams < 4000 then
			local ccf = cm.CFrame
			local L = PR.lastCam
			if not L or (ccf.Position - L.Position).Magnitude > 0.01 or ccf.LookVector:Dot(L.LookVector) < 0.99999 or cm.FieldOfView ~= PR.lastFov then
				PR.lastCam, PR.lastFov = ccf, cm.FieldOfView
				table.insert(PR.cams, { t = t, s = scf:ToObjectSpace(ccf), y = mr and mr.CFrame:ToObjectSpace(ccf) or nil, fov = rd(cm.FieldOfView, 2),
					ty = cm.CameraType.Name ~= "Custom" and cm.CameraType.Name or nil })
			end
		end
		-- (each live mover's body: where it is that frame)
		for _, e in pairs(PR.live) do
			local hp = e.part
			if hp and hp:IsA("BasePart") and hp.Parent then
				local pth = e.path
				if #pth < 1200 then pth[#pth + 1] = { t = t, p = scf:PointToObjectSpace(hp.Position), v = scf:VectorToObjectSpace(hp.AssemblyLinearVelocity) } end
			end
		end
	end
	function PR.start()
		PR.on = enabled()
		if not PR.on then return end
		for _, c in PR.conns or {} do pcall(function() c:Disconnect() end) end
		PR.conns, PR.seenM, PR.live = {}, setmetatable({}, { __mode = "k" }), {}
		PR.movers, PR.bodies, PR.jumps, PR.anchors, PR.groups, PR.invokes = {}, {}, {}, {}, {}, {}
		PR.queries, PR.tcalls, PR.impulses, PR.kicks, PR.cams, PR.hums, PR.hstate = {}, {}, {}, {}, {}, {}, {}
		PR.pivots, PR.sent, PR.sentLast, PR.sentSkipped = {}, {}, {}, nil
		PR.lastCam, PR.lastFov = nil, nil
		HK.q2 = true
		PR.t0 = Rec.t0 or now()
		local r = myRoot()
		PR.startCF = r and r.CFrame or CFrame.new()
		-- (movers already on when it started)
		for _, c in bodies() do
			for _, d in c:GetDescendants() do if PROPS[d.ClassName] then pcall(onMover, d) end end
		end
		PR.conns[#PR.conns + 1] = workspace.DescendantAdded:Connect(function(d)
			if PROPS[d.ClassName] then task.defer(function() pcall(onMover, d) end) end
		end)
		PR.conns[#PR.conns + 1] = RS.Heartbeat:Connect(function() pcall(PR.frame) end)
		if not PR.invWrapped then PR.invWrapped = true pcall(PR.wrapInvokes) end
	end
	function PR.take()
		if not PR.on then return nil end
		PR.on = false
		HK.q2 = (X.NBX and X.NBX.on) or false
		for _, c in PR.conns or {} do pcall(function() c:Disconnect() end) end
		PR.conns = {}
		for _, e in pairs(PR.live or {}) do if not e.removedAt then e.stillOn = true end end
		local o = { movers = PR.movers, bodies = PR.bodies, jumps = PR.jumps, anchors = PR.anchors, groups = PR.groups, invokes = PR.invokes, startCF = PR.startCF,
			queries = PR.queries, tcalls = PR.tcalls, impulses = PR.impulses, kicks = PR.kicks, cams = PR.cams, hums = PR.hums, hooks = HK.installed or false,
			pivots = PR.pivots, sent = PR.sent, sentSkipped = PR.sentSkipped }
		for _, e in o.movers do e.model, e.part = nil, nil end
		return o
	end

	-- (3.33) Queries / AnimCalls / Impulses - the recording's Precise and the Nightbound deep session both write them
	function X.prExtraOut(a, pr, tm)
		local function v(x) return val(x) end
		local function o3(x) return x and v(x) or "nil" end
		a("\t\tQueries = { -- the game's OWN hitbox / ray queries on this screen (GetPartBoundsInBox / InRadius / GetPartsInPart / Raycast / Blockcast / Spherecast / Shapecast):")
		a("\t\t\t-- CFrameFromYou / FromYou = from your root then (fwd = -Z); Size / Radius; DirFromYou + Length = a cast's direction; Filter; what it found (Chars = characters in it); Script = who asked")
		for _, q in pr.queries or {} do
			local f = q.filter
			a(string.format("\t\t\t{ At = %s, Method = %q%s%s%s%s%s%s%s%s%s%s%s%s%s%s%s },", tm(q.at), q.m,
				q.cfYou and (", CFrameFromYou = " .. v(q.cfYou)) or "", q.fromYou and (", FromYou = " .. v3l(q.fromYou)) or "",
				q.cfStart and (", CFrameFromStart = " .. v(q.cfStart)) or (q.fromStart and (", FromStart = " .. v3l(q.fromStart)) or ""),
				q.size and (", Size = " .. v(q.size)) or "", q.radius and (", Radius = " .. v(q.radius)) or "", q.shape and (", Shape = " .. qs(q.shape .. (q.partShape and (" " .. q.partShape) or ""))) or "",
				q.dirYou and (", DirFromYou = " .. v3l(q.dirYou)) or "", q.len and (", Length = " .. fn(q.len, 3)) or "",
				f and string.format(", Filter = { %s, N = %s%s%s }", qs(f.type), tostring(f.n or 0), f.list and (", " .. qs(f.list)) or "", f.group and f.group ~= "Default" and (", Group = " .. qs(f.group)) or "") or "",
				q.hit and (", Hit = " .. qs(q.hit)) or "", q.hitFromYou and (", HitFromYou = " .. v3l(q.hitFromYou)) or "", q.hitDist and (", HitDistance = " .. fn(q.hitDist, 3)) or "",
				q.found and (", Found = " .. q.found) or "", q.chars and (", Chars = " .. qs(q.chars)) or "", q.script and (", Script = " .. qs(q.script)) or ""))
		end
		a("\t\t},")
		a("\t\tAnimCalls = { -- the game's own calls on animation tracks: Play(fade, weight, speed) / Stop(fade) / AdjustSpeed(speed) / AdjustWeight(weight, fade); TimePosition / Speed / Length then")
		for _, x in pr.tcalls or {} do
			a(string.format("\t\t\t{ At = %s, Call = %q, Id = \"rbxassetid://%s\", Args = { %s }, TimePosition = %s, Speed = %s, Length = %s },", tm(x.at), tostring(x.m), tostring(x.id), x.args,
				x.tp and fn(x.tp, 3) or "nil", x.speed and fn(x.speed, 3) or "nil", x.len and fn(x.len, 3) or "nil"))
		end
		a("\t\t},")
		a("\t\tImpulses = { -- ApplyImpulse calls on this screen: World / FromStart / LocalToBody (its root then), Mass, DV = the speed it adds")
		for _, x in pr.impulses or {} do
			a(string.format("\t\t\t{ At = %s, Call = %q, Who = %s, Part = %s, World = %s, FromStart = %s, LocalToBody = %s, Mass = %s, DV = %s },", tm(x.at), tostring(x.m), qs(x.who), qs(x.part),
				o3(x.world), o3(x.fromStart), o3(x.localToBody), x.mass and fn(x.mass, 3) or "nil", x.dv and fn(x.dv, 3) or "nil"))
		end
		a("\t\t},")
	end
	-- the write-up: Precise = { ... } in the recording
	function X.preciseOut(rec, a, tm)
		local pr = rec.precise
		if not pr then return end
		local function v(x) return val(x) end
		local function tbl(t)
			local o = {}
			for k, x in pairs(t or {}) do o[#o + 1] = string.format("%s = %s", tostring(k), v(x)) end
			table.sort(o)
			return "{ " .. table.concat(o, ", ") .. " }"
		end
		a("\tPrecise = { -- (3.26; every game since 3.33) what moved bodies, exactly. Positions / velocities: FromStart = from where YOU stood when it began (fwd = -Z);")
		a("\t\t-- FromYou / LocalToYou = from your root at that moment; AboveYourY = target Y minus your root's Y then; At = seconds from start")
		a(string.format("\t\tStartWorld = %s,", v(pr.startCF)))
		a("\t\tMovers = {")
		for _, e in pr.movers do
			a(string.format("\t\t\t{ At = %s, Who = %s, Class = %q, Name = %s, On = %s, Lasted = %s%s,", tm(e.at), qs(e.who), e.class, qs(e.name), qs(e.host),
				e.lasted and fn(e.lasted, 3) or "nil", e.stillOn and ", StillOnAtEnd = true" or ""))
			a("\t\t\t\tProps = " .. tbl(e.props) .. ",")
			a("\t\t\t\tTarget = " .. tbl(e.t) .. ",")
			if e.hostStart then a("\t\t\t\tBodyFromStart = " .. v(e.hostStart) .. ",") end
			if #e.changes > 0 then
				a("\t\t\t\tChanges = {")
				for _, c in e.changes do
					a(string.format("\t\t\t\t\t{ At = %s, Prop = %q, Value = %s%s },", tm(c.at), c.prop, v(c.value), c.t and (", Target = " .. tbl(c.t)) or ""))
				end
				a("\t\t\t\t},")
			end
			if #e.path > 0 then
				local L = {}
				local step = math.max(1, math.floor(#e.path / 120))
				for i = 1, #e.path, step do
					local p = e.path[i]
					L[#L + 1] = string.format("{ %s, %s, %s }", fn(p.t, 3), v3l(p.p), v3l(p.v))
				end
				a("\t\t\t\tBodyPath = { -- { At, FromStart, Velocity (start space) } while it was on")
				a("\t\t\t\t\t" .. table.concat(L, ",\n\t\t\t\t\t"))
				a("\t\t\t\t},")
			end
			a("\t\t\t},")
		end
		a("\t\t},")
		a("\t\tBodies = { -- every frame: P = from start, V = velocity (start space), Yaw = facing (0 = your start's forward), A = anchored, G = collision group, PS / AR = PlatformStand / AutoRotate, St = humanoid state;")
		a("\t\t\t-- (3.34) R / RY = anyone else from YOUR root that frame (position, facing from yours: 180 = facing you) - grab / hold offsets")
		for nm, B in pairs(pr.bodies) do
			a(string.format("\t\t\t[%s] = {", qs(nm)))
			for _, f in B.frames do
				a(string.format("\t\t\t\t{ %s, P = %s, V = %s, Yaw = %s%s%s%s%s%s%s },", fn(f.t, 3), v3l(f.p), v3l(f.v), fn(f.yaw, 1), f.a and ", A = true" or "",
					f.g and f.g ~= "Default" and (", G = " .. qs(f.g)) or "", f.ps and ", PS = true" or "", f.ar == false and ", AR = false" or "", f.st and (", St = " .. qs(f.st)) or "",
					f.rp and (", R = " .. v3l(f.rp) .. ", RY = " .. fn(f.ry, 1)) or ""))
			end
			a("\t\t\t},")
		end
		a("\t\t},")
		a("\t\tJumps = { -- a body set somewhere between two frames (a CFrame set / teleport)")
		for _, j in pr.jumps do a(string.format("\t\t\t{ At = %s, Who = %s, From = %s, To = %s, Distance = %s },", tm(j.at), qs(j.who), v3l(j.from), v3l(j.to), fn(j.dist, 2))) end
		a("\t\t},")
		a("\t\tAnchors = {")
		for _, x in pr.anchors do a(string.format("\t\t\t{ At = %s, Who = %s, Anchored = %s },", tm(x.at), qs(x.who), tostring(x.anchored))) end
		a("\t\t},")
		a("\t\tGroupsAndTurning = {")
		for _, x in pr.groups do
			if x.autoRotate ~= nil then a(string.format("\t\t\t{ At = %s, Who = %s, AutoRotate = %s },", tm(x.at), qs(x.who), tostring(x.autoRotate)))
			else a(string.format("\t\t\t{ At = %s, Who = %s, CollisionGroup = %s, Was = %s },", tm(x.at), qs(x.who), qs(x.to), qs(x.from))) end
		end
		a("\t\t},")
		-- (3.33) ---------------------------------------------------------------------------------------------
		local function o3(x) return x and v(x) or "nil" end
		a("\t\tHooksInstalled = " .. tostring(pr.hooks) .. ", -- (Queries / AnimCalls / Impulses need the executor's hookmetamethod)")
		X.prExtraOut(a, pr, tm)
		a("\t\tKicks = { -- a body's velocity changed by more than 25 in one frame (a knockback / velocity set): DV (start space), DVLocal (to that body), its speed after")
		for _, x in pr.kicks or {} do
			a(string.format("\t\t\t{ At = %s, Who = %s, DV = %s, DVLocal = %s, Speed = %s },", tm(x.at), qs(x.who), v3l(x.dv), v3l(x.dvLocal), fn(x.speed, 2)))
		end
		a("\t\t},")
		a("\t\tHumanoid = { -- you / victims: WalkSpeed / JumpPower / HipHeight / Sit / MaxHealth ... as they changed")
		for _, x in pr.hums or {} do
			a(string.format("\t\t\t{ At = %s, Who = %s, Prop = %q, Value = %s, Was = %s },", tm(x.at), qs(x.who), x.prop, v(x.value), v(x.was)))
		end
		a("\t\t},")
		a("\t\tCamera = { -- each frame it moved: S = from your start, Y = from your root then, Fov, Type (when not Custom)")
		do
			local L = pr.cams or {}
			local step = math.max(1, math.floor(#L / 1500))
			for i2 = 1, #L, step do
				local x = L[i2]
				a(string.format("\t\t\t{ %s, S = %s, Y = %s, Fov = %s%s },", fn(x.t, 3), v(x.s), o3(x.y), fn(x.fov, 2), x.ty and (", Type = " .. qs(x.ty)) or ""))
			end
		end
		a("\t\t},")
		-- (3.34) each movement command and what it did to that body (from the frames above)
		do
			local GRAB = { Set = true, SetOffset = true, SetBound = true, Detach = true, Grab = true, Release = true, CarryCharacter = true, ThrowCharacter = true }
			local function frames(nm) local B = pr.bodies[nm] return B and B.frames or nil end
			local function yawCF(y) return CFrame.Angles(0, math.rad(y or 0), 0) end
			a("\t\tCommands = { -- every movement command (Velocity settings, knockback, BodyMover, ApplyVelocity, createMover, grabs...) and what it did to that body, measured from Bodies:")
			a("\t\t\t-- Before = its speed just before; Peak / PeakLocal = the fastest it went in the next 0.6s (start space / its own facing at the command, fwd = -Z), PeakAt = how long after;")
			a("\t\t\t-- Moved = how far it went by +0.25 / +0.5 / +1s in its own facing; Mover = a mover that appeared on it with the command")
			for _, e in pairs(rec.events) do
				local lab = e.data and e.data.label
				if e.cat == "VELOCITY" or (e.cat == "REMOTE" and lab and GRAB[lab]) then
					local nm = e.who
					if not nm or not pr.bodies[nm] then nm = "YOU" end
					local fr = frames(nm)
					local t0 = e.rt
					local line = string.format("\t\t\t{ At = %s, Who = %s, What = %s", tm(t0), qs(nm), qs(lab or "?"))
					if fr and #fr > 1 then
						local f0, bsum, bn = nil, Vector3.zero, 0
						for _, f in fr do
							if f.t < t0 and f.t >= t0 - 0.1 then bsum = bsum + f.v bn = bn + 1 end
							if not f0 and f.t >= t0 then f0 = f end
						end
						if f0 then
							local ycf = yawCF(f0.yaw)
							local pk, pkT = nil, nil
							local moved = {}
							for _, f in fr do
								if f.t >= t0 and f.t <= t0 + 0.6 and (not pk or f.v.Magnitude > pk.Magnitude) then pk, pkT = f.v, f.t end
								for _, dt in { 0.25, 0.5, 1 } do
									if not moved[dt] and f.t >= t0 + dt then moved[dt] = ycf:VectorToObjectSpace(f.p - f0.p) end
								end
							end
							line = line .. string.format(", Before = %s", fn(bn > 0 and (bsum / bn).Magnitude or f0.v.Magnitude, 2))
							if pk then line = line .. string.format(", Peak = %s, PeakLocal = %s, PeakAt = %s", v3l(pk), v3l(ycf:VectorToObjectSpace(pk)), fn(pkT - t0, 3)) end
							local ml = {}
							for _, dt in { 0.25, 0.5, 1 } do if moved[dt] then ml[#ml + 1] = string.format("[%s] = %s", tostring(dt), v3l(moved[dt])) end end
							if #ml > 0 then line = line .. ", Moved = { " .. table.concat(ml, ", ") .. " }" end
						end
					end
					for _, mv in pr.movers do
						if mv.who == nm and mv.at >= t0 - 0.05 and mv.at <= t0 + 0.25 then
							line = line .. string.format(", Mover = %s", qs(mv.class .. " " .. mv.name .. " +" .. fn(mv.at - t0, 3) .. "s"))
							break
						end
					end
					a(line .. ", Sent = " .. qs(string.sub(e.text or "", 1, 500)) .. " },")
				end
			end
			a("\t\t},")
		end
		a("\t\tPivots = { -- the game's own PivotTo / SetPrimaryPartCFrame on characters (you / victims) and effects: the target, from your root then and from your start")
		for _, x in pr.pivots or {} do
			a(string.format("\t\t\t{ At = %s, Call = %q, %s, Name = %s, FromYou = %s, FromStart = %s },", tm(x.at), tostring(x.m), x.who and ("Who = " .. qs(x.who)) or "Effect = true",
				qs(x.name), x.cfYou and v(x.cfYou) or "nil", v(x.cfStart)))
		end
		a("\t\t},")
		a("\t\tSent = { -- everything you sent the server while recording (FireServer / InvokeServer): your inputs' exact times" .. (pr.sentSkipped and (" (" .. pr.sentSkipped .. " more of the every-frame ones not kept)") or ""))
		for _, x in pr.sent or {} do a(string.format("\t\t\t{ At = %s, Remote = %s, Call = %q, Args = %s },", tm(x.at), qs(x.name), tostring(x.m), qs(x.args))) end
		a("\t\t},")
		a("\t\tInvokes = { -- the server asked your screen (RemoteFunction): what it got back (a camera: FromStart / FromYou / LookFromStart)")
		for _, x in pr.invokes do
			local rs = {}
			for i, r in pairs(x.results) do
				rs[#rs + 1] = string.format("{ Value = %s%s%s%s }", v(r.value), r.fromStart and (", FromStart = " .. v(r.fromStart)) or "", r.fromYou and (", FromYou = " .. v(r.fromYou)) or "",
					r.lookFromStart and (", LookFromStart = " .. v3l(r.lookFromStart)) or "")
			end
			a(string.format("\t\t\t{ At = %s, Name = %s, Path = %s, Returned = { %s } },", tm(x.at), qs(x.name), qs(x.path), table.concat(rs, ", ")))
		end
		a("\t\t},")
		-- (each thing at its time inside your attack animation then - from this recording's own animation starts / speeds / markers)
		local anims, marks = {}, {}
		for _, e in pairs(rec.events) do
			if e.cat == "ANIM" and e.who == "YOU" and not e.data.kind and (e.data.priority == "Action" or e.data.priority == "Action2" or e.data.priority == "Action3" or e.data.priority == "Action4") then
				anims[#anims + 1] = { at = e.rt, id = e.data.id, speed = tonumber(e.data.speed) or 1, len = tonumber(e.data.length) or 0 }
			elseif e.cat == "MARKER" and e.who == "YOU" then
				marks[#marks + 1] = { at = e.rt, name = e.data.name or "?", animAt = e.data.at }
			end
		end
		local function clock(t)
			local cur = nil
			for _, A in anims do if A.at <= t + 1e-3 and (A.len <= 0 or t <= A.at + A.len / math.max(A.speed, 0.05) + 0.05) then cur = A end end
			if not cur then for _, A in anims do if A.at <= t + 1e-3 then cur = A end end end
			local mk = nil
			for _, M in marks do if M.at <= t + 1e-3 then mk = M end end
			return cur, mk
		end
		a("\t\tAnimClock = { -- Anim = your attack animation playing then, AnimTime = how far into it (its markers' clock), LastMarker = the marker just before (and how long before)")
		local function line(t, what)
			local A, M = clock(t)
			if not A then return end
			a(string.format("\t\t\t{ At = %s, What = %s, Anim = \"rbxassetid://%s\", AnimTime = %s%s },", tm(t), qs(what), tostring(A.id), fn((t - A.at) * A.speed, 3),
				M and string.format(", LastMarker = %s, Since = %s", qs(M.name), fn(t - M.at, 3)) or ""))
		end
		for _, M in marks do line(M.at, "marker " .. M.name) end
		for _, e in pairs(rec.events) do
			if e.cat == "EFFECT" then line(e.rt, "effect " .. tostring(e.data.func or e.data.name or "?"))
			elseif e.cat == "HIT" then line(e.rt, "damage " .. tostring(e.data.target or e.who) .. " " .. fn(math.abs(e.data.amount or 0), 2))
			elseif e.cat == "STATE" and e.data.kind ~= "humanoidState" then line(e.rt, "state " .. string.sub(e.text or "", 1, 60)) end
		end
		for _, x in pr.movers do line(x.at, "mover + " .. x.class .. " on " .. x.who) if x.removedAt then line(x.removedAt, "mover - " .. x.class .. " on " .. x.who) end end
		for _, x in pr.anchors do line(x.at, (x.anchored and "anchored " or "unanchored ") .. x.who) end
		for _, x in pr.jumps do line(x.at, "jump " .. x.who .. " " .. fn(x.dist, 1)) end
		for _, x in pr.kicks or {} do line(x.at, "kick " .. x.who .. " " .. fn(x.dv.Magnitude, 1)) end
		for _, x in pr.queries or {} do if x.chars or x.m ~= "Raycast" then line(x.at, "query " .. x.m .. (x.chars and (" found " .. x.chars) or "")) end end
		for _, x in pr.tcalls or {} do line(x.at, "anim " .. tostring(x.m) .. " " .. tostring(x.id)) end
		for _, x in pr.sent or {} do line(x.at, "sent " .. x.name) end
		for _, x in pr.pivots or {} do if x.who then line(x.at, "pivot " .. x.who) end end
		for _, e in pairs(rec.events) do if e.cat == "VELOCITY" then line(e.rt, "move " .. tostring(e.data and e.data.label or "?") .. " " .. tostring(e.who or "YOU")) end end
		a("\t\t},")
		a("\t},")
	end
end


-- (3.27) Nightbound adapter -------------------------------------------------------------------------------------------
-- Nightbound: a shooter / survival game. Its gun and melee client modules (GunStorage.Mods.Main, MeleeStorage.Mods.Main)
-- are required then destroyed, so nothing of them is left to wrap - the moves are read from the network both ways:
--   in  (server → you): GunStorage.Events (Shoot / Projectile: someone's shot, its visuals; Hit / GotHit; Action /
--       Prepare), MeleeStorage.Events (Hit / Equipped), Throwables (Throw / Arm), Events.Player (Damage, HitMarker,
--       DamageDirection, Downed, KilledPlayer, Ragdoll, KB, ThrowCharacter, CarryCharacter, WalkSpeed, Parkour,
--       Bash, GearAbility, CamShake, Flashbang, DisableActions, SetCutscenePart...)
--   out (you → server, needs hookmetamethod): the same folders' FireServer / InvokeServer - your shot (origin,
--       direction, spread...), swing, block, hits you claim, throws, bash, gear ability
-- plus its bindables (Blood, DamageNumber, CinematicMode, Haptics, ProjectileHit...) and the viewmodel's animations
X.NBFX = { Shoot = true, Projectile = true, Throw = true, Arm = true, GearAbility = true, Bash = true, Prepare = true, Action = true, Equipped = true }
X.NBHIT = { Hit = true, GotHit = true, Damage = true, HitMarker = true, DamageDirection = true, Downed = true, KilledPlayer = true, Negate = true, DeathInfo = true }
X.NBMOVE = { Ragdoll = true, KB = true, ThrowCharacter = true, CarryCharacter = true, WalkSpeed = true, Parkour = true, Teleport = true, DisableActions = true }
X.NBCAM = { CamShake = true, CameraShake = true, Flashbang = true, SetCutscenePart = true }
X.NBQUIET = { Stamina = true, StaminaNeeded = true, UpdateStates = true, Xp = true, ProgressGui = true, Notify = true, Popup = true, UpdateJournal = true,
	UpdateBadges = true, Update = true, Waypoint = true, RemoveWaypoint = true, Ping = true }
X.NBBINDS = { Blood = true, DamageNumber = true, CinematicMode = true, Haptics = true, ProjectileHit = true, WindShake = true, Wind = true, Bar = true, DA = true,
	SH = true, SI = true, SIT = true, SUP = true, TSH = true }
function X.nbCat(nm)
	if X.NBFX[nm] then return "EFFECT" end
	if X.NBHIT[nm] then return "HIT" end
	if X.NBMOVE[nm] then return "VELOCITY" end
	if X.NBCAM[nm] then return "CAMERA" end
	return "REMOTE"
end
-- (what you sent: logged as yours - anyone it names is who you hit, tracked from now)
function X.outLog(re, a, method)
	if Rec.state == "idle" then return end
	local nm = re.Name
	local pre = (re.Parent and re.Parent.Parent and re.Parent.Parent.Name == "GunStorage" and "Gun.") or
		(re.Parent and re.Parent.Parent and re.Parent.Parent.Name == "MeleeStorage" and "Melee.") or ((re.Parent and re.Parent.Name or "?") .. ".")
	local o, vics = {}, {}
	local function scan(v, d)
		if typeof(v) == "Instance" then
			local c = chOf(v)
			if c and not isMe(c) then vics[c] = true end
		elseif type(v) == "table" and d < 3 then
			for _, x in pairs(v) do scan(x, d + 1) end
		end
	end
	for i = 1, a.n do o[i] = ser(a[i]) scan(a[i], 0) end
	for c in pairs(vics) do markV(c, "hit") end
	if Rec.state == "armed" and (C.StartOnRemote or GAME.name == "NB") then startRec("you sent " .. pre .. nm, "startup") end
	local cat = X.NBHIT[nm] and "HIT" or (X.NBFX[nm] and "EFFECT" or "INPUT")
	log(cat, me(), "⇢ you " .. (method == "InvokeServer" and "invoked " or "sent ") .. pre .. nm .. " " .. string.sub(table.concat(o, ", "), 1, 400),
		{ remote = pre .. nm, label = nm, args = a, n = a.n, outgoing = true, method = method, full = X.full and X.full(a) or nil })
end
-- (its bindables: what its own scripts fire here - a named effect, by the bindable's name)
X.nbBound = setmetatable({}, { __mode = "k" })
function X.nbBind(b)
	if X.nbBound[b] then return end
	X.nbBound[b] = true
	b.Event:Connect(function(...)
		if Rec.state == "idle" or GENV.__MoveLogger ~= Self then return end
		local a = table.pack(...)
		pcall(X.namedFx, "Bindable", b.Name, a, "local")
	end)
end
function X.nbHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	GAME.outRemotes = GAME.outRemotes or setmetatable({}, { __mode = "k" })
	local function claim(re, prefix)
		if re:IsA("RemoteFunction") then GAME.outRemotes[re] = true return end
		if not (re:IsA("RemoteEvent") or re.ClassName == "UnreliableRemoteEvent") then
			if re:IsA("BindableEvent") and X.NBBINDS[re.Name] then pcall(X.nbBind, re) end
			return
		end
		GAME.outRemotes[re] = true
		local nm = re.Name
		GAME.remoteFn[re] = function(l, n)
			if X.NBQUIET[nm] then return end
			local cat = X.nbCat(nm)
			local a = { n = n, table.unpack(l, 1, n) }
			if cat == "EFFECT" then return X.namedFx(prefix .. "Events", nm, a, "server") end
			-- (the one it's about - you, or someone hit: their reactions are tracked from here)
			for i = 1, n do
				local c = typeof(l[i]) == "Instance" and chOf(l[i]) or nil
				if c and not isMe(c) and cat == "HIT" then markV(c, "hit") end
			end
			return X.pktLog(nm, a, cat, prefix)
		end
	end
	for _, pair in { { "GunStorage", "Gun." }, { "MeleeStorage", "Melee." } } do
		local f = REP:FindFirstChild(pair[1])
		local ev = f and f:FindFirstChild("Events")
		if ev then
			for _, d in ev:GetDescendants() do claim(d, pair[2]) end
			ev.DescendantAdded:Connect(function(d) claim(d, pair[2]) end)
		end
	end
	-- (3.33) every remote in ReplicatedStorage: what you send on it (loot, shop, stash, inventory, minigames...)
	for _, d in REP:GetDescendants() do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then GAME.outRemotes[d] = true end
	end
	REP.DescendantAdded:Connect(function(d)
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then GAME.outRemotes[d] = true end
	end)
	local evs = REP:FindFirstChild("Events")
	if evs then
		for _, sub in { "Player", "Throwables", "Items", "Actions" } do
			local f = evs:FindFirstChild(sub)
			if f then
				for _, d in f:GetDescendants() do claim(d, sub .. ".") end
				f.DescendantAdded:Connect(function(d) claim(d, sub .. ".") end)
			end
		end
	end
	for _, b in REP:GetChildren() do
		if b:IsA("BindableEvent") and X.NBBINDS[b.Name] then pcall(X.nbBind, b) end
	end
	-- (first person: the viewmodel in the camera plays your animations - RED's watcher)
	local function watchCam()
		local cam = workspace.CurrentCamera
		if cam and X.vmWatch then pcall(X.vmWatch, cam) end
	end
	task.defer(watchCam)
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCam)
	-- (3.28) its session, on by itself if you asked for that
	if C.NBAuto then task.delay(3, function() pcall(X.NBS.start) if X.paintSes then pcall(X.paintSes) end end) end
end

-- (3.28) NIGHTBOUND SESSION --------------------------------------------------------------------------------------------
-- Log while you play. Turn it on (Record tab: "Session"), then just play: every NPC near you is catalogued and watched.
--   Catalog (per NPC type, once): its Settings module(s) in full (Nightbound's NPCs carry their whole attack table -
--     Swings / CustomSwings: animation, hitbox limbs, Delay, Duration, Cooldown, CustomCooldown, Walkspeed, Endlag,
--     Hit {Damage, Knockback, Ragdoll, Shake, StatusEffects...}), its Humanoid (health, speeds, hip height), its
--     attributes, its animations and sounds, what's inside it
--   Behaviour (every NPC near you, 10 times a second): idle / wander / chase (moving at you), when it first came
--     for you and from how far (aggro), how fast it chases, when it gave up; each attack - which one (its animation
--     matched to its Settings), from how far, how long until it hit you (the real wind-up), for how much; your hits
--     on it (what you were holding); its attribute / speed / state changes; its sounds; its death
--   Encounters: each fight from the first aggro / hit to its death or 15s apart - a short timeline
--   Profiles: per NPC type, all of that summed up (ranges, wind-ups, damage, gaps between attacks, aggro range)
-- Saved to MoveLogger_nightbound.txt every 60s (executor writefile) and when you turn it off (also copied).
X.NBS = { on = false }
do
	local S = X.NBS
	local function T() return rd(now() - (S.t0 or now()), 3) end
	-- (a table in full, deep - Settings are 4-5 levels)
	local function deep(v, d, seen)
		d = d or 0
		seen = seen or {}
		local t = typeof(v)
		if t == "table" then
			if seen[v] then return '"<cycle>"' end
			if d > 9 then return "{…}" end
			seen[v] = true
			local keys = {}
			for k in pairs(v) do keys[#keys + 1] = k end
			table.sort(keys, function(a, b)
				if type(a) == type(b) and (type(a) == "number" or type(a) == "string") then return a < b end
				return tostring(a) < tostring(b)
			end)
			local o = {}
			local ind = string.rep("\t", d + 1)
			for _, k in keys do
				local key = type(k) == "number" and ("[" .. k .. "]") or (string.match(tostring(k), "^[%a_][%w_]*$") and tostring(k) or ("[" .. qs(tostring(k)) .. "]"))
				o[#o + 1] = ind .. key .. " = " .. deep(v[k], d + 1, seen)
			end
			seen[v] = nil
			if #o == 0 then return "{}" end
			return "{\n" .. table.concat(o, ",\n") .. "\n" .. string.rep("\t", d) .. "}"
		elseif t == "function" then
			local okN, nm = pcall(debug.info, v, "n")
			return qs("<function" .. ((okN and nm and nm ~= "") and (" " .. nm) or "") .. ">")
		elseif t == "NumberRange" then return string.format("NumberRange.new(%s, %s)", fn(v.Min, 4), fn(v.Max, 4))
		elseif t == "Color3" then return string.format("Color3.fromRGB(%d, %d, %d)", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5))
		elseif t == "NumberSequence" or t == "ColorSequence" then
			local o = {}
			for _, k in v.Keypoints do o[#o + 1] = fn(k.Time, 3) .. ":" .. (t == "NumberSequence" and fn(k.Value, 3) or string.format("%d,%d,%d", math.floor(k.Value.R * 255), math.floor(k.Value.G * 255), math.floor(k.Value.B * 255))) end
			return qs(t .. "(" .. table.concat(o, " ") .. ")")
		elseif t == "Vector2" then return string.format("Vector2.new(%s, %s)", fn(v.X, 3), fn(v.Y, 3))
		elseif t == "Instance" then return qs("<" .. v.ClassName .. " " .. v:GetFullName() .. ">")
		end
		local ok, s = pcall(X.full, v)
		return ok and s or qs(tostring(v))
	end
	S.deep = deep
	local function stat(list)
		if #list == 0 then return "nil" end
		local mn, mx, sum = math.huge, -math.huge, 0
		for _, x in list do mn = math.min(mn, x) mx = math.max(mx, x) sum = sum + x end
		return string.format("{ Min = %s, Avg = %s, Max = %s, N = %d }", fn(mn, 3), fn(sum / #list, 3), fn(mx, 3), #list)
	end
	local function push(list, x, cap) if #list < (cap or 400) then list[#list + 1] = x end end
	local function idOf(s) return string.match(tostring(s or ""), "%d+") end
	-- (its attacks: every table in its Settings with an Animation - named by where it sits)
	local function attacksIn(tbl, path, out, depth)
		if type(tbl) ~= "table" or depth > 6 then return end
		if type(tbl.Animation) == "string" and idOf(tbl.Animation) then
			out[idOf(tbl.Animation)] = { name = path, data = tbl }
		end
		if type(tbl.ID) == "string" and type(tbl.Name) == "string" and idOf(tbl.ID) then
			out[idOf(tbl.ID)] = out[idOf(tbl.ID)] or { name = path .. "(" .. tbl.Name .. ")", data = tbl, other = true }
		end
		for k, v in pairs(tbl) do
			if type(v) == "table" then attacksIn(v, path == "" and tostring(k) or (path .. "." .. tostring(k)), out, depth + 1) end
		end
	end
	local function treeOf(m)
		local o, n = {}, 0
		local function walk(x, ind, d)
			for _, c in x:GetChildren() do
				if n > 120 then return end
				if not (c:IsA("BasePart") and c.Parent == m) or d > 0 then
					n = n + 1
					local extra = ""
					if c:IsA("ValueBase") then local ok, v = pcall(function() return c.Value end) if ok then extra = " = " .. tostring(v) end end
					if c:IsA("Animation") then extra = " " .. tostring(c.AnimationId) end
					if c:IsA("Sound") then extra = " " .. tostring(c.SoundId) end
					o[#o + 1] = ind .. c.ClassName .. " " .. c.Name .. extra
				end
				if d < 3 and not c:IsA("BasePart") then walk(c, ind .. "  ", d + 1) end
			end
		end
		walk(m, "", 0)
		return o
	end
	local function typeOf(m)
		local key = m.Name
		local P0 = S.types[key]
		if P0 then return P0 end
		local h = m:FindFirstChildOfClass("Humanoid")
		local P1 = { name = key, seen = 0, settings = {}, attacks = {}, unknown = {}, aggro = {}, chase = {}, deaths = 0, killTimes = {}, myHits = {},
			attrs = m:GetAttributes(), tree = treeOf(m), anims = {}, sounds = {}, states = {} }
		if h then
			P1.hum = { MaxHealth = h.MaxHealth, WalkSpeed = h.WalkSpeed, JumpPower = h.JumpPower, HipHeight = h.HipHeight, RigType = h.RigType.Name }
			P1.hattrs = h:GetAttributes()
		end
		P1.mods = {}
		S.types[key] = P1
		for _, d in m:GetDescendants() do S.catalogDesc(P1, m, d) end
		S.order[#S.order + 1] = key
		return P1
	end
	-- (a module / animation inside an NPC - also ones that come later: its weapon (ServerMeleeModel) is given to it as
	-- it first comes for you)
	function S.catalogDesc(P1, m, d)
		if d:IsA("ModuleScript") then
			local path = string.sub(d:GetFullName(), #m:GetFullName() + 2)
			if P1.mods[path] then return end
			P1.mods[path] = true
			local ok, v = pcall(require, d)
			P1.settings[#P1.settings + 1] = { path = path, ok = ok, value = ok and v or tostring(v) }
			if ok and type(v) == "table" then
				local found = {}
				attacksIn(v, "", found, 0)
				for id, a in found do
					if not P1.attacks[id] then
						a.starts, a.windups, a.dmg, a.gaps, a.speed = {}, {}, {}, {}, {}
						P1.attacks[id] = a
					end
				end
			end
		elseif d:IsA("Animation") then
			local k = d.Name .. " " .. tostring(d.AnimationId)
			for _, x in P1.anims do if x == k then return end end
			if #P1.anims < 80 then P1.anims[#P1.anims + 1] = k end
		end
	end
	local function isNPC(m)
		if not (m and m:IsA("Model")) then return false end
		local h = m:FindFirstChildOfClass("Humanoid")
		if not h or not m:FindFirstChild("HumanoidRootPart") then return false end
		if P:GetPlayerFromCharacter(m) then return false end
		-- (your own first-person viewmodel - in the camera - is a rig too: yours, not an NPC)
		local cam = workspace.CurrentCamera
		if cam and m:IsDescendantOf(cam) then return false end
		return true
	end
	local function ev(N, kind, text, extra)
		local e = { t = T(), kind = kind, text = text }
		if extra then for k, v in extra do e[k] = v end end
		local E = N.enc
		if E then push(E.events, e, 500) end
	end
	local function encounter(N, why)
		if N.enc then N.enc.last = now() return N.enc end
		local E = { npc = N.model.Name, from = T(), why = why, events = {}, last = now(), id = #S.encs + 1 }
		S.encs[#S.encs + 1] = E
		N.enc = E
		return E
	end
	local function closeEnc(N, why)
		local E = N.enc
		if not E then return end
		E.to = T()
		E.ended = why
		N.enc = nil
	end
	local function myTool()
		-- (3.30: Nightbound's guns are in the viewmodel, not a Tool - the deep session knows which)
		local w = X.NBX and X.NBX.weaponName and X.NBX.weaponName()
		if w then return w end
		local c = me()
		local t = c and c:FindFirstChildOfClass("Tool")
		return t and t.Name or "(nothing)"
	end
	local function track(m)
		if S.npcs[m] or not isNPC(m) then return end
		local h = m:FindFirstChildOfClass("Humanoid")
		local r = m:FindFirstChild("HumanoidRootPart")
		local P1 = typeOf(m)
		P1.seen = P1.seen + 1
		local N = { model = m, hum = h, root = r, type = P1, conns = {}, state = "idle", hp = h.Health, born = now(), lastAtk = {}, lastAnimEv = {} }
		S.npcs[m] = N
		local function add(c) N.conns[#N.conns + 1] = c end
		local an = h:FindFirstChildOfClass("Animator")
		local function hookAn(a)
			add(a.AnimationPlayed:Connect(function(tr)
				if not S.on then return end
				local id = idOf(tr.Animation and tr.Animation.AnimationId)
				if not id then return end
				local atk = P1.attacks[id]
				local mr = myRoot()
				local dist = mr and rd((mr.Position - r.Position).Magnitude, 2) or -1
				if atk and not atk.other then
					encounter(N, "attack")
					push(atk.starts, dist)
					push(atk.speed, rd(tr.Speed, 3))
					local last = N.lastAtk[id]
					if last then push(atk.gaps, rd(now() - last, 3)) end
					N.lastAtk[id] = now()
					N.pending = { id = id, at = now(), atk = atk }
					ev(N, "attack", atk.name .. " from " .. fn(dist, 1) .. " studs", { attack = atk.name, dist = dist, anim = id })
				else
					local u = P1.unknown[id]
					if not u then u = { n = 0, len = rd(tr.Length, 3), prio = tr.Priority.Name, looped = tr.Looped, dists = {} } P1.unknown[id] = u end
					u.n = u.n + 1
					push(u.dists, dist, 60)
					if atk then u.name = atk.name end
					if atk or (tr.Priority.Value >= Enum.AnimationPriority.Action.Value and now() - (N.lastAnimEv[id] or 0) > 0.25) then
						N.lastAnimEv[id] = now()
						ev(N, "anim", (atk and atk.name or ("anim " .. id)) .. " (" .. tr.Priority.Name .. ") from " .. fn(dist, 1), { anim = id, dist = dist })
					end
				end
			end))
		end
		if an then hookAn(an) end
		add(h.ChildAdded:Connect(function(c) if c:IsA("Animator") then hookAn(c) end end))
		add(h.HealthChanged:Connect(function(hp)
			if not S.on then return end
			local diff = N.hp - hp
			N.hp = hp
			if diff > 0.01 then
				encounter(N, "you hit it")
				push(P1.myHits, rd(diff, 2), 400)
				ev(N, "damaged", "−" .. fn(diff, 1) .. " (" .. myTool() .. ")", { amount = rd(diff, 2), tool = myTool() })
			end
			if hp <= 0 and not N.dead then
				N.dead = true
				P1.deaths = P1.deaths + 1
				if N.enc then push(P1.killTimes, rd(now() - (S.t0 + N.enc.from), 2)) end
				ev(N, "died", "died")
				closeEnc(N, "died")
			end
		end))
		add(h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if not S.on then return end
			ev(N, "walkspeed", "WalkSpeed → " .. fn(h.WalkSpeed, 2), { value = h.WalkSpeed })
			P1.states["WalkSpeed " .. fn(h.WalkSpeed, 1)] = (P1.states["WalkSpeed " .. fn(h.WalkSpeed, 1)] or 0) + 1
		end))
		add(m.AttributeChanged:Connect(function(k)
			if not S.on then return end
			local v = m:GetAttribute(k)
			if typeof(v) == "Vector3" then
				-- (a point it keeps updating - Nightbound's Focus: where it's looking / aiming): how far from you, 2 a second
				if now() - (N.lastFocus or 0) < 0.5 then return end
				N.lastFocus = now()
				local mr = myRoot()
				local off = mr and rd((v - mr.Position).Magnitude, 2) or -1
				P1.focus = P1.focus or {}
				push(P1.focus, off, 600)
				ev(N, "focus", k .. " is " .. fn(off, 1) .. " studs from you", { attr = k, fromYou = off })
				return
			end
			ev(N, "attr", k .. " = " .. tostring(v), { attr = k, value = tostring(v) })
			local key = "attr " .. k .. " = " .. tostring(v)
			P1.states[key] = (P1.states[key] or 0) + 1
		end))
		add(m.ChildAdded:Connect(function(c)
			if not S.on or c:IsA("BasePart") then return end
			ev(N, "child", "+ " .. c.ClassName .. " " .. c.Name)
		end))
		add(m.DescendantAdded:Connect(function(d)
			if not S.on then return end
			if d:IsA("ModuleScript") or d:IsA("Animation") then task.defer(function() pcall(S.catalogDesc, P1, m, d) end) return end
			if not d:IsA("Sound") then return end
			local id = idOf(d.SoundId)
			if id then P1.sounds[d.Name .. " " .. id] = (P1.sounds[d.Name .. " " .. id] or 0) + 1 end
		end))
		for _, d in m:GetDescendants() do
			if d:IsA("Sound") then
				add(d.Played:Connect(function()
					if not S.on then return end
					local id = idOf(d.SoundId)
					if id then
						P1.sounds[d.Name .. " " .. id] = (P1.sounds[d.Name .. " " .. id] or 0) + 1
						ev(N, "sound", "♪ " .. d.Name .. " " .. id)
					end
				end))
			end
		end
		add(m.AncestryChanged:Connect(function(_, p)
			if p == nil then
				closeEnc(N, "gone")
				for _, c in N.conns do pcall(function() c:Disconnect() end) end
				S.npcs[m] = nil
			end
		end))
	end
	S.track = track
	S.typeOf = typeOf
	S.attacksIn = attacksIn
	-- (you took damage: from the attack that's pending, the closest NPC that's attacking)
	local function onMyHit(diff)
		local best, bt = nil, 2
		for _, N in pairs(S.npcs) do
			local p = N.pending
			if p and now() - p.at < bt then best, bt = N, now() - p.at end
		end
		if best then
			local p = best.pending
			best.pending = nil
			push(p.atk.windups, rd(bt, 3))
			push(p.atk.dmg, rd(diff, 2))
			ev(best, "hityou", p.atk.name .. " hit you for " .. fn(diff, 1) .. " after " .. fn(bt, 3) .. "s", { attack = p.atk.name, windup = rd(bt, 3), amount = rd(diff, 2) })
		else
			S.unattributed[#S.unattributed + 1] = { t = T(), amount = rd(diff, 2) }
		end
	end
	-- (10 times a second: every NPC near you - what it's doing)
	local acc = 0
	local function step(dt)
		if not S.on then return end
		acc = acc + dt
		if acc < 0.1 then return end
		local stepT = acc
		acc = 0
		local mr = myRoot()
		if not mr then return end
		for m, N in pairs(S.npcs) do
			local r = N.root
			if r and r.Parent and not N.dead then
				local to = mr.Position - r.Position
				local dist = to.Magnitude
				if dist < 300 then
					local v = r.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
					local sp = v.Magnitude
					local flatTo = to * Vector3.new(1, 0, 1)
					local closing = flatTo.Magnitude > 0.1 and v:Dot(flatTo.Unit) or 0
					local st = (sp > 1.5 and closing > sp * 0.6) and "chase" or (sp > 1.5 and "wander" or "idle")
					if st ~= N.state then
						-- (a state must hold for 0.3s before it counts)
						if N.cand ~= st then N.cand, N.candAt = st, now() end
						if now() - N.candAt >= 0.3 then
							local was = N.state
							N.state = st
							N.cand = nil
							if st == "chase" and not N.aggroed then
								N.aggroed = true
								push(N.type.aggro, rd(dist, 2))
								encounter(N, "chased you")
								ev(N, "aggro", "came for you from " .. fn(dist, 1) .. " studs", { dist = rd(dist, 2) })
							end
							ev(N, "state", was .. " → " .. st .. " at " .. fn(dist, 1) .. " studs", { from = was, to = st, dist = rd(dist, 2) })
							N.type.states["state " .. st] = (N.type.states["state " .. st] or 0) + 1
							if was == "chase" and st ~= "chase" then N.type.gaveUp = N.type.gaveUp or {} push(N.type.gaveUp, rd(dist, 2)) end
						end
					end
					if st == "chase" then push(N.type.chase, rd(sp, 2), 600) end
					if N.enc then
						N.enc.last = now()
						local E = N.enc
						E.track = E.track or {}
						if #E.track < 1200 then E.track[#E.track + 1] = { T(), rd(dist, 1), rd(sp, 1), st } end
					end
				end
				-- (no contact for 15s, far away: that fight's over)
				if N.enc and now() - N.enc.last > 15 and dist > 150 then closeEnc(N, "apart") N.aggroed = false end
			end
		end
	end
	-- (your weapons: the viewmodel's Settings - each one you equip, once)
	function S.weapons()
		local cam = workspace.CurrentCamera
		if not cam then return end
		for _, d in cam:GetDescendants() do
			if d:IsA("ModuleScript") then
				local vm = d:FindFirstAncestorOfClass("Model")
				local key = (vm and vm.Name or "?") .. "/" .. d.Name .. " · " .. tostring((X.NBX.weaponName and X.NBX.weaponName()) or (me() and me():FindFirstChildOfClass("Tool") and me():FindFirstChildOfClass("Tool").Name) or "?")
				if not S.wpns[key] then
					local ok, v = pcall(require, d)
					S.wpns[key] = { ok = ok, value = ok and v or tostring(v), at = T() }
					S.worder[#S.worder + 1] = key
				end
			end
		end
	end
	function S.scan()
		for _, root in { workspace:FindFirstChild("NPCs"), workspace:FindFirstChild("Chars"), workspace } do
			if root then
				for _, d in root:GetDescendants() do
					if d:IsA("Humanoid") and d.Parent then pcall(track, d.Parent) end
				end
			end
		end
	end
	function S.start()
		if S.on then return end
		S.on = true
		S.t0 = now()
		S.when = os.date("%Y-%m-%d %H:%M:%S")
		S.npcs, S.types, S.order, S.encs, S.unattributed, S.conns = {}, {}, {}, {}, {}, {}
		S.wpns, S.worder = {}, {}
		task.spawn(function()
			while S.on do
				pcall(S.weapons)
				task.wait(2)
			end
		end)
		S.scan()
		S.conns[#S.conns + 1] = workspace.DescendantAdded:Connect(function(d)
			if d:IsA("Humanoid") then task.delay(0.5, function() pcall(track, d.Parent) end) end
		end)
		S.conns[#S.conns + 1] = RS.Heartbeat:Connect(function(dt) pcall(step, dt) end)
		local function hookMe(c)
			local h = c and c:WaitForChild("Humanoid", 10)
			if not h then return end
			local hp = h.Health
			S.conns[#S.conns + 1] = h.HealthChanged:Connect(function(v)
				local d = hp - v
				hp = v
				if S.on and d > 0.01 then pcall(onMyHit, d) end
			end)
		end
		task.spawn(hookMe, me())
		S.conns[#S.conns + 1] = LP.CharacterAdded:Connect(hookMe)
		task.spawn(function()
			while S.on do
				task.wait(60)
				if S.on then pcall(S.save, false) end
			end
		end)
		-- (3.30) and the deep one with it
		if C.NBDeep ~= false then pcall(X.NBX.start) end
		if toast then toast("Nightbound session: on - just play") end
	end
	function S.text()
		local L = {}
		local function a(s) L[#L + 1] = s end
		a("-- MoveLogger · Nightbound session · " .. tostring(S.when) .. " · " .. fn(now() - (S.t0 or now()), 0) .. "s · NPC types " .. #S.order .. " · encounters " .. #S.encs)
		a("-- Types[name].Settings: the NPC's own Settings module(s) in full; Attacks: each attack from them, as seen - Range = how far you were when it started,")
		a("-- Windup = from its animation starting to you taking damage, Damage = what you took, Gap = between two of the same attack; Aggro = how far it came for you from")
		a("return {")
		a("\tGame = \"Nightbound\", Started = " .. qs(S.when or "?") .. ", Duration = " .. fn(now() - (S.t0 or now()), 1) .. ",")
		a("\tTypes = {")
		for _, key in S.order do
			local P1 = S.types[key]
			a("\t\t[" .. qs(key) .. "] = {")
			a("\t\t\tSeen = " .. P1.seen .. ", Deaths = " .. P1.deaths .. ", TimeToKill = " .. stat(P1.killTimes) .. ",")
			a("\t\t\tHumanoid = " .. deep(P1.hum or {}, 3) .. ",")
			a("\t\t\tAttributes = " .. deep(P1.attrs or {}, 3) .. ",")
			a("\t\t\tHumanoidAttributes = " .. deep(P1.hattrs or {}, 3) .. ",")
			a("\t\t\tAggro = " .. stat(P1.aggro) .. ", GaveUp = " .. stat(P1.gaveUp or {}) .. ", ChaseSpeed = " .. stat(P1.chase) .. ",")
			a("\t\t\tYourHitsOnIt = " .. stat(P1.myHits) .. ",")
			a("\t\t\tFocusFromYou = " .. stat(P1.focus or {}) .. ", -- (a point it kept updating (Focus): how far from you it was)")
			a("\t\t\tAttacks = {")
			local ids = {}
			for id in P1.attacks do ids[#ids + 1] = id end
			table.sort(ids, function(x, y) return P1.attacks[x].name < P1.attacks[y].name end)
			for _, id in ids do
				local A = P1.attacks[id]
				a(string.format("\t\t\t\t[%s] = { Anim = \"rbxassetid://%s\", Seen = %d, Range = %s, Windup = %s, Damage = %s, Gap = %s, AnimSpeed = %s%s },", qs(A.name), id, #A.starts,
					stat(A.starts), stat(A.windups), stat(A.dmg), stat(A.gaps), stat(A.speed), A.other and ", NotAnAttack = true" or ""))
			end
			a("\t\t\t},")
			a("\t\t\tOtherAnimations = {")
			for id, u in P1.unknown do
				a(string.format("\t\t\t\t[\"%s\"] = { Seen = %d, Length = %s, Priority = %q, Looped = %s, Range = %s%s },", id, u.n, fn(u.len, 3), u.prio, tostring(u.looped), stat(u.dists), u.name and (", Settings = " .. qs(u.name)) or ""))
			end
			a("\t\t\t},")
			local sl = {}
			for k, n in P1.sounds do sl[#sl + 1] = string.format("[%s] = %d", qs(k), n) end
			a("\t\t\tSounds = { " .. table.concat(sl, ", ") .. " },")
			local stl = {}
			for k, n in P1.states do stl[#stl + 1] = string.format("[%s] = %d", qs(k), n) end
			a("\t\t\tStates = { " .. table.concat(stl, ", ") .. " },")
			a("\t\t\tAnimations = " .. deep(P1.anims, 3) .. ",")
			a("\t\t\tSettings = {")
			for _, s in P1.settings do
				a("\t\t\t\t{ Path = " .. qs(s.path) .. ", Value = " .. (s.ok and deep(s.value, 4) or qs("couldn't require: " .. tostring(s.value))) .. " },")
			end
			a("\t\t\t},")
			a("\t\t\tInside = {")
			for _, line in P1.tree do a("\t\t\t\t" .. qs(line) .. ",") end
			a("\t\t\t},")
			a("\t\t},")
		end
		a("\t},")
		a("\tYourWeapons = { -- (your viewmodel's Settings, per weapon you held)")
		for _, k in S.worder or {} do
			local w = S.wpns[k]
			a("\t\t[" .. qs(k) .. "] = " .. (w.ok and deep(w.value, 2) or qs("couldn't require: " .. tostring(w.value))) .. ",")
		end
		a("\t},")
		a("\tEncounters = { -- each fight: its events (At = seconds from the session start) and Track = { At, distance to you, speed, state } every 0.1s")
		for _, E in S.encs do
			a(string.format("\t\t{ Id = %d, NPC = %s, From = %s, To = %s, StartedBy = %s, Ended = %s,", E.id, qs(E.npc), fn(E.from, 2), E.to and fn(E.to, 2) or "nil", qs(E.why), qs(E.ended or "still going")))
			a("\t\t\tEvents = {")
			for _, e in E.events do
				local x = {}
				for k, v in e do if k ~= "t" and k ~= "text" and k ~= "kind" then x[#x + 1] = k .. " = " .. (type(v) == "string" and qs(v) or tostring(v)) end end
				a(string.format("\t\t\t\t{ %s, %q, %s%s },", fn(e.t, 3), e.kind, qs(e.text), #x > 0 and (", " .. table.concat(x, ", ")) or ""))
			end
			a("\t\t\t},")
			if E.track then
				local tl = {}
				for _, p in E.track do tl[#tl + 1] = string.format("{ %s, %s, %s, %q }", fn(p[1], 2), fn(p[2], 1), fn(p[3], 1), p[4]) end
				a("\t\t\tTrack = { " .. table.concat(tl, ", ") .. " },")
			end
			a("\t\t},")
		end
		a("\t},")
		local ul = {}
		for _, u in S.unattributed do ul[#ul + 1] = string.format("{ %s, %s }", fn(u.t, 2), fn(u.amount, 2)) end
		a("\tDamageNotFromAnAttack = { " .. table.concat(ul, ", ") .. " }, -- (you took damage with no NPC attack just before: falls, guns, status effects)")
		a("}")
		return table.concat(L, "\n")
	end
	function S.save(final)
		if not S.t0 then return end
		local txt = S.text()
		local saved = typeof(writefile) == "function" and pcall(writefile, "MoveLogger_nightbound.txt", txt)
		if final then
			if copyText then pcall(copyText, txt, "Nightbound session") end
			if toast then toast("Nightbound session saved" .. (saved and " → MoveLogger_nightbound.txt" or "") .. " (and copied)") end
		end
		return txt
	end
	function S.stop()
		if not S.on then return end
		S.on = false
		pcall(X.NBX.stop)
		for _, c in S.conns or {} do pcall(function() c:Disconnect() end) end
		for _, N in pairs(S.npcs or {}) do
			closeEnc(N, "session ended")
			for _, c in N.conns do pcall(function() c:Disconnect() end) end
		end
		pcall(S.save, true)
	end
end


-- (3.30 / 3.31) NIGHTBOUND DEEP SESSION ---------------------------------------------------------------------------------------
-- Runs with the Nightbound session (same on / off). Everything it can see, at little cost (all event-driven; the big
-- snapshots run a few ms a frame in the background; every list is capped):
--   Storage   once: every gun / melee / throwable model in GunStorage / MeleeStorage (Assets, Eqs, Projectiles, Shells,
--             Sounds...) as paste-ready builders (meshes, textures, SurfaceAppearances, sizes, offsets, welds,
--             attachments, emitters, lights, sounds) + every weapon's Settings module in full (all guns, not only yours)
--   Weapons   each time what you hold changes: your viewmodel (arms + gun) as a builder with where it sits from the
--             camera, and the third-person gun on your character (others see it) - which weapon it is (by name)
--   Viewmodel every animation played on it and on you (id, its name from the Settings, speed, length) with its markers
--             (the Settings' own marker names + the usual ones) and when it stopped; where the viewmodel sits from the
--             camera 20 times a second while it moves (sway / recoil / aim / run), the camera from your head (shake), FOV
--   Shots     everything you send (Shoot / Hit / Reload / Swing / Block / Throw ...) in full, the spread of each shot
--             (its direction vs where you looked) and where it started from the camera; everything the server sends
--             back (damage, hit markers, kills, knockback...) and the game's own bindables (DamageNumber, Blood ...)
--   Bullets   every bullet (FastCast's cosmetic parts in workspace.Debris.Guns): its template, its flight (positions,
--             speed, drop), how long, where it ended - yours and others'
--   Effects   everything new in workspace.Debris / Terrain / the camera (muzzle flashes, shells, impacts, blood, holes,
--             tracers): a builder of the first few of each kind, how many, how long they lasted, where; every :Emit()
--             and emitter / light switched on and off in your viewmodel
--   Screen    Lighting and every post effect (ColorCorrection, Blur, Bloom, SunRays, DepthOfField, Atmosphere, Sky) at
--             the start, and every change to them after; camera FOV / type / subject / CameraOffset changes
--   Sounds    every sound played (id, where, volume, pitch)
--   You       your health (each hit you took and what the server said just before), your attributes / speeds
--   UI        the UI recorder runs all session: every HUD element at the start as a builder (exact layouts), every popup
--             (hit markers, damage numbers, kill feed, ammo...), every change and tween (UI animations), viewports
-- Files: MoveLogger_nightbound_storage.txt (Storage + every weapon's Settings, once), MoveLogger_nightbound_assets.txt
-- (the rest but UI) and MoveLogger_nightbound_ui.txt - every 120s and when the session stops.
X.NBX = { on = false }
do
	local D = X.NBX
	local function T() return rd(now() - (D.t0 or now()), 3) end
	local function cam() return workspace.CurrentCamera end
	local function cap(list, x, n) if #list < n then list[#list + 1] = x return true end return false end
	local function conn(sig, f) local c = sig:Connect(f) D.conns[#D.conns + 1] = c return c end
	local MARKERS = { "Fire", "Shoot", "Eject", "Shell", "Bolt", "MagOut", "MagIn", "MagHit", "DropMag", "HideMag", "ShowMag", "Chamber", "Pump",
		"Inspect", "Equip", "Unequip", "Swing", "Hit", "Release", "Throw", "Pin", "Load", "Insert", "Close", "Open", "Click", "Step", "Sound" }
	local LPROPS = { "Ambient", "Brightness", "ClockTime", "ColorShift_Bottom", "ColorShift_Top", "EnvironmentDiffuseScale", "EnvironmentSpecularScale",
		"ExposureCompensation", "FogColor", "FogEnd", "FogStart", "GeographicLatitude", "GlobalShadows", "OutdoorAmbient", "ShadowSoftness" }
	local POST = { ColorCorrectionEffect = true, BlurEffect = true, BloomEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true, Atmosphere = true, Sky = true, Clouds = true }
	-- (a builder of something: budget nodes)
	local function snapOf(root, nodes)
		local ok, tree = pcall(X.snap, root, { n = C.TreeNodes - (nodes or 1500) })
		return ok and tree or nil
	end
	local function lit(v) return X.lit(v) or qs(ser(v)) end
	-- (the weapon you hold: a viewmodel model's name that's one of GunStorage / MeleeStorage's, else a Tool's)
	local GENERIC = { ViewModel = true, GeneralViewModel = true, Arms = true, ["Left Arm"] = true, ["Right Arm"] = true, Camera = true }
	function D.weaponName()
		-- (3.31: what you last asked the server to equip - Nightbound's gun model is merged into "ViewModel")
		if D.equipped then return D.equipped end
		local known = D.known or {}
		local c = cam()
		if c then
			for _, m in c:GetChildren() do
				if m:IsA("Model") then
					if known[m.Name] and not GENERIC[m.Name] then return m.Name end
					for _, k in m:GetChildren() do if known[k.Name] and not GENERIC[k.Name] then return k.Name end end
				end
			end
		end
		local ch = me()
		local t = ch and ch:FindFirstChildOfClass("Tool")
		if t then return t.Name end
		for _, k in { "Equipped", "CurrentWeapon", "Weapon", "Gun", "Holding" } do
			local v = ch and ch:GetAttribute(k)
			if type(v) == "string" and v ~= "" then return v end
		end
		return nil
	end
	---------------------------------------------------------------------------------------------------- storage (once)
	local function storage()
		local roots = {}
		for _, nm in { "GunStorage", "MeleeStorage", "ThrowableStorage", "ItemStorage", "GearStorage" } do
			local f = REP:FindFirstChild(nm)
			if f then roots[#roots + 1] = f end
		end
		D.known = {}
		local nodes = 0
		for _, f in roots do
			for _, top in f:GetChildren() do
				if top.Name ~= "Mods" and top.Name ~= "Events" and not top:IsA("LuaSourceContainer") then
					-- (each model / part / folder of assets in it: its own builder)
					local items = top:IsA("Folder") and top:GetChildren() or { top }
					for _, it in items do
						X.check()
						D.known[it.Name] = true
						if nodes < 120000 and not it:IsA("LuaSourceContainer") then
							local tree = snapOf(it, 5000)
							if tree then
								nodes = nodes + 1
								cap(D.storage, { path = f.Name .. "." .. top.Name .. "." .. it.Name, class = it.ClassName, tree = tree }, 1500)
							end
						end
					end
				end
			end
			-- (every weapon's Settings: its stats)
			for _, d in f:GetDescendants() do
				if d:IsA("ModuleScript") and (d.Name == "Settings" or d.Name == "Config" or d.Name == "Stats") then
					X.check()
					local ok, v = pcall(require, d)
					cap(D.settings, { path = sp(d, 5), ok = ok, value = ok and v or tostring(v) }, 400)
					if ok and type(v) == "table" then
						-- (its markers - listened for on every animation)
						local function mk(t, depth)
							if depth > 4 then return end
							for k, x in pairs(t) do
								if k == "Markers" and type(x) == "table" then
									for _, n in x do if type(n) == "string" and not table.find(MARKERS, n) then MARKERS[#MARKERS + 1] = n end end
								elseif type(x) == "table" then mk(x, depth + 1) end
							end
						end
						pcall(mk, v, 0)
					end
				end
			end
		end
		-- (ReplicatedStorage's own effect pieces: Slide, TerrainHit, Flesh ... - small things only)
		-- (3.31: only pieces with effects in them - not the map props it keeps there; 80 at most)
		local nfx = 0
		for _, it in REP:GetChildren() do
			if nfx < 80 and (it:IsA("Attachment") or it:IsA("BasePart") or it:IsA("Model") or it:IsA("ParticleEmitter") or it:IsA("Folder")) then
				X.check()
				local fx = it:IsA("ParticleEmitter") or it:IsA("Attachment")
				if not fx then
					for _, d in it:GetDescendants() do
						if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Sound") or d:IsA("Light") then fx = true break end
					end
				end
				if fx then
					local tree = snapOf(it, 1500)
					if tree then nfx = nfx + 1 cap(D.storage, { path = "ReplicatedStorage." .. it.Name, class = it.ClassName, tree = tree }, 1500) end
				end
			end
		end
		D.storageDone = T()
		-- (written as soon as it's read - once)
		task.spawn(function() pcall(D.save, false) end)
	end
	---------------------------------------------------------------------------------------------------- weapons held
	local function sig()
		local c = cam()
		local o = {}
		if c then for _, m in c:GetChildren() do if m:IsA("Model") then o[#o + 1] = m.Name .. "#" .. #m:GetChildren() end end end
		local ch = me()
		if ch then
			for _, k in ch:GetChildren() do if k:IsA("Tool") or k:IsA("Model") then o[#o + 1] = "c:" .. k.Name end end
			local h = ch:FindFirstChild("Holsters")
			if h then for _, k in h:GetChildren() do o[#o + 1] = "h:" .. k.Name end end
		end
		table.sort(o)
		return table.concat(o, "|")
	end
	local function takeWeapon(key)
		local c = cam()
		local w = { key = key, at = T(), name = D.weaponName(), viewmodels = {}, third = {} }
		if c then
			for _, m in c:GetChildren() do
				if m:IsA("Model") then
					X.check()
					local piv = sf(function() return m:GetPivot() end)
					w.viewmodels[#w.viewmodels + 1] = { name = m.Name, fromCamera = piv and c.CFrame:ToObjectSpace(piv), tree = snapOf(m, 6000) }
				end
			end
		end
		local ch = me()
		if ch then
			for _, x in X.wpnScan(ch) do
				X.check()
				w.third[#w.third + 1] = { name = x.name, class = x.class, hand = x.hand, limb = x.limb and x.limb.Name, fromLimb = x.fromLimb, fromRoot = x.fromRoot,
					joint = x.jinfo, tree = snapOf(x.root, 4000) }
			end
			local h = ch:FindFirstChild("Holsters")
			if h and #h:GetChildren() > 0 then w.holsters = snapOf(h, 4000) end
		end
		cap(D.weapons, w, 60)
	end
	---------------------------------------------------------------------------------------------------- animations
	local function nameOf(id)
		local n = D.animNames[id]
		if n ~= nil then return n or nil end
		D.animNames[id] = false
		for _, s in D.settings do
			if s.ok and type(s.value) == "table" and type(s.value.Animations) == "table" then
				for _, a in s.value.Animations do
					if type(a) == "table" and aid(a.ID or a.Id or a.Animation) == id then
						D.animNames[id] = tostring(a.Name) .. " (" .. tostring(a.LoadOn or "?") .. ") · " .. s.path
						return D.animNames[id]
					end
				end
			end
		end
		return nil
	end
	local function hookAnimator(an, where)
		if D.anSeen[an] then return end
		D.anSeen[an] = true
		conn(an.AnimationPlayed, function(tr)
			if not D.on then return end
			local id = aid(tr.Animation and tr.Animation.AnimationId or "") or "?"
			local e = { t = T(), where = where, id = id, name = nameOf(id), speed = rd(tr.Speed, 3), length = rd(tr.Length, 3), looped = tr.Looped,
				prio = tr.Priority.Name, weapon = D.weaponName(), marks = {} }
			-- (3.33: 0 until it has loaded - read again)
			if e.length <= 0 then task.delay(0.5, function() pcall(function() if e.length <= 0 then e.length = rd(tr.Length, 3) end end) end) end
			if not cap(D.anims, e, 4000) then return end
			if D.trSeen[tr] then e.reused = true end
			D.trSeen[tr] = true
			local cs = {}
			for _, m in MARKERS do
				local ok, s = pcall(tr.GetMarkerReachedSignal, tr, m)
				if ok and s then
					cs[#cs + 1] = s:Connect(function(param)
						if #e.marks < 40 then e.marks[#e.marks + 1] = { m, rd(tr.TimePosition, 3), param ~= nil and tostring(param) or nil } end
					end)
				end
			end
			cs[#cs + 1] = tr.KeyframeReached:Connect(function(k)
				if #e.marks < 40 and k ~= "Keyframe" then e.marks[#e.marks + 1] = { "kf:" .. k, rd(tr.TimePosition, 3) } end
			end)
			local st
			st = tr.Stopped:Connect(function()
				e.stopped = rd(T() - e.t, 3)
				for _, c in cs do c:Disconnect() end
				st:Disconnect()
			end)
			task.delay(30, function() for _, c in cs do c:Disconnect() end end)
		end)
	end
	---------------------------------------------------------------------------------------------------- remotes
	local function argsOf(a, n)
		local o = {}
		for i = 1, math.min(n, 12) do o[i] = X.full(a[i]) end
		local s = table.concat(o, ", ")
		return #s > 900 and (string.sub(s, 1, 900) .. "…") or s
	end
	local function remLog(dir, name, a, n)
		local R = D.rems[dir .. name]
		if not R then
			R = { dir = dir, name = name, n = 0, list = {} }
			D.rems[dir .. name] = R
			D.remOrder[#D.remOrder + 1] = dir .. name
		end
		R.n = R.n + 1
		if #R.list < 300 then R.list[#R.list + 1] = { T(), argsOf(a, n) } end
		-- (3.33) any object in it that isn't a character: the loot container / station / item, what's in it
		pcall(D.objectsIn, a, n, dir .. name)
	end
	-- (a shot: its direction vs where you looked, where it started from the camera)
	local function shot(a, n)
		local c = cam()
		if not c then return end
		local look = c.CFrame.LookVector
		local s = { t = T(), weapon = D.weaponName() }
		for i = 1, n do
			local v = a[i]
			if typeof(v) == "Vector3" then
				local m = v.Magnitude
				if m > 0.9 and m < 1.1 then s.spread = rd(math.deg(math.acos(math.clamp(v.Unit:Dot(look), -1, 1))), 3)
				elseif not s.from then s.from = c.CFrame:PointToObjectSpace(v) end
			elseif typeof(v) == "CFrame" then
				s.spread = s.spread or rd(math.deg(math.acos(math.clamp(v.LookVector:Dot(look), -1, 1))), 3)
				s.from = s.from or c.CFrame:PointToObjectSpace(v.Position)
			elseif type(v) == "table" then
				for _, x in pairs(v) do
					if typeof(x) == "Vector3" and x.Magnitude > 0.9 and x.Magnitude < 1.1 and not s.spread then s.spread = rd(math.deg(math.acos(math.clamp(x.Unit:Dot(look), -1, 1))), 3) end
				end
			end
		end
		D.lastShot = now()
		cap(D.shots, s, 3000)
	end
	function D.hk(kind, inst, a, b, t)
		if kind == "Query" or kind == "Track" or kind == "Impulse" or kind == "Pivot" then
			pcall(X.PR.hk, kind, inst, a, b, t, D.pr, function(tt) return rd(tt - (D.t0 or tt), 3) end)
			return
		end
		if kind == "Sent" then return end
		if kind == "Ret" then
			-- (3.33) what the server answered your ask
			local nm = (inst.Parent and inst.Parent.Parent and inst.Parent.Parent.Name or "?") .. "." .. (inst.Parent and inst.Parent.Name or "?") .. "." .. inst.Name
			remLog("⇠ answered ", nm, a, a.n or #a)
			return
		end
		if kind == "Out" then
			local nm = (inst.Parent and inst.Parent.Parent and inst.Parent.Parent.Name or "?") .. "." .. inst.Name
			remLog("⇢ ", nm, a, a.n or #a)
			-- (3.31) an equip: its name (the first string sent), and what you hold - looked at again a moment later
			if inst.Name == "Equip" or inst.Name == "Equipped" or inst.Name == "Unequip" then
				local s
				for i = 1, (a.n or #a) do
					local v = a[i]
					if type(v) == "string" and v ~= "" then s = v break end
					if typeof(v) == "Instance" then s = v.Name break end
				end
				if inst.Name == "Unequip" then D.equipped = nil elseif s then D.equipped = s end
				for _, dl in { 0.6, 1.8 } do
					task.delay(dl, function() if D.on then X.job(takeWeapon, "equip " .. tostring(D.equipped) .. " +" .. dl) end end)
				end
			end
			if inst.Name == "Shoot" or inst.Name == "Fire" or inst.Name == "Projectile" then pcall(shot, a, a.n or #a) end
			if inst.Name == "Reload" then cap(D.reloads, { T(), D.weaponName() }, 500) end
		elseif kind == "Emit" then
			if not (typeof(inst) == "Instance" and inst.Parent) then return end
			local c = cam()
			local inVM = c and inst:IsDescendantOf(c)
			local k = (inVM and "viewmodel " or "") .. sp(inst, 4)
			local E = D.emits[k]
			if not E then
				E = { path = k, n = 0, total = 0, times = {} }
				D.emits[k] = E
				D.emitOrder[#D.emitOrder + 1] = k
				if #D.emitOrder < 300 then X.job(function() E.tree = snapOf(inst, 200) end) end
			end
			E.n = E.n + 1
			E.total = E.total + (tonumber(a) or 0)
			if #E.times < 40 then E.times[#E.times + 1] = { T(), tonumber(a) or 0, D.lastShot and rd(now() - D.lastShot, 3) or nil } end
		end
	end
	---------------------------------------------------------------------------------------------------- bullets
	local flights = setmetatable({}, { __mode = "k" })
	local function endFlight(p, F, why)
		flights[p] = nil
		F.dur = rd(F.last - F.t0, 3)
		F.ended = why
		local n = #F.path
		if n >= 2 then
			local a, b = F.path[1], F.path[n]
			local dist = (Vector3.new(b[2], b[3], b[4]) - Vector3.new(a[2], a[3], a[4])).Magnitude
			F.dist = rd(dist, 2)
			F.speed = F.dur > 0 and rd(dist / F.dur, 1) or nil
			-- (drop: how far below the straight line from the first two samples it ended)
			if n >= 3 then
				local p1, p2 = Vector3.new(a[2], a[3], a[4]), Vector3.new(F.path[2][2], F.path[2][3], F.path[2][4])
				local dir = (p2 - p1)
				if dir.Magnitude > 0.01 then
					local along = (Vector3.new(b[2], b[3], b[4]) - p1):Dot(dir.Unit)
					F.drop = rd((p1 + dir.Unit * along).Y - b[3], 3)
				end
			end
		end
	end
	local function watchBullet(p)
		if D.bSeen[p] or not p:IsA("BasePart") then return end
		D.bSeen[p] = true
		conn(p:GetPropertyChangedSignal("CFrame"), function()
			if not D.on then return end
			local pos = p.Position
			local F = flights[p]
			if pos.Y > 1e7 then
				if F then endFlight(p, F, "returned") end
				return
			end
			local t = now()
			if not F then
				local c = cam()
				local fromCam = c and (pos - c.CFrame.Position).Magnitude or 0
				F = { name = p.Name, t0 = t, at = T(), path = {}, mine = D.lastShot ~= nil and t - D.lastShot < 0.35 and fromCam < 25, fromCamera = rd(fromCam, 2),
					weapon = D.weaponName() }
				flights[p] = F
				if not cap(D.bullets, F, 600) then flights[p] = nil return end
				D.bKinds[p.Name] = (D.bKinds[p.Name] or 0) + 1
				if not D.bTpl[p.Name] then
					D.bTpl[p.Name] = true
					X.job(function() cap(D.bTemplates, { name = p.Name, tree = snapOf(p, 400) }, 40) end)
				end
			end
			F.last = t
			local n = #F.path
			if n < 40 or (n < 120 and n % 3 == 0) then F.path[#F.path + 1] = { rd(t - F.t0, 3), rd(pos.X, 2), rd(pos.Y, 2), rd(pos.Z, 2) } end
		end)
	end
	local function bulletStep()
		local t = now()
		for p, F in pairs(flights) do if t - F.last > 0.3 then endFlight(p, F, "stopped") end end
	end
	---------------------------------------------------------------------------------------------------- new things
	local function newThing(i, where)
		if not D.on or D.bSeen[i] then return end
		if i:IsA("BasePart") and i.Parent and i.Parent.Name == "Guns" then return end
		local k = where .. " " .. i.ClassName .. " '" .. i.Name .. "'"
		local K = D.kinds[k]
		if not K then
			if #D.kindOrder >= 500 then return end
			K = { key = k, n = 0, life = {}, where = {}, snaps = {} }
			D.kinds[k] = K
			D.kindOrder[#D.kindOrder + 1] = k
		end
		K.n = K.n + 1
		local born = now()
		local c = cam()
		local pos = sf(function()
			return (i:IsA("BasePart") and i.Position) or (i:IsA("Attachment") and i.WorldPosition) or (i:IsA("Model") and i:GetPivot().Position) or nil
		end)
		if pos and c and #K.where < 12 then
			K.where[#K.where + 1] = { rd((pos - c.CFrame.Position).Magnitude, 2), c.CFrame:PointToObjectSpace(pos), D.lastShot and rd(born - D.lastShot, 3) or nil }
		end
		if #K.snaps < 3 then
			-- (a moment later - the game fills it in after parenting)
			task.delay(0.03, function()
				if i.Parent then X.job(function() local tr = snapOf(i, 1200) if tr then K.snaps[#K.snaps + 1] = tr end end) end
			end)
		end
		if #K.life < 30 then
			local cc
			cc = i.AncestryChanged:Connect(function(_, par)
				if par == nil then
					cc:Disconnect()
					if #K.life < 30 then K.life[#K.life + 1] = rd(now() - born, 3) end
				end
			end)
			task.delay(60, function() if cc.Connected then cc:Disconnect() end end)
		end
	end
	---------------------------------------------------------------------------------------------------- sounds
	local function hookSound(s)
		if D.sSeen[s] or not s:IsA("Sound") then return end
		D.sSeen[s] = true
		conn(s.Played, function()
			if not D.on then return end
			local id = aid(s.SoundId) or "?"
			D.sCount[id] = (D.sCount[id] or 0) + 1
			if D.sCount[id] <= 25 then
				local c = cam()
				local par = s.Parent
				local pos = par and ((par:IsA("BasePart") and par.Position) or (par:IsA("Attachment") and par.WorldPosition))
				cap(D.sounds, { T(), id, s.Name, sp(s, 4), rd(s.Volume, 3), rd(s.PlaybackSpeed, 3), pos and c and rd((pos - c.CFrame.Position).Magnitude, 1) or nil,
					D.lastShot and rd(now() - D.lastShot, 3) or nil }, 6000)
			end
		end)
	end
	---------------------------------------------------------------------------------------------------- screen
	local lastChg = {}
	local function chg(obj, prop, where)
		local key = tostring(obj) .. prop
		local t = now()
		local L = lastChg[key]
		if L and t - L < 0.05 then
			-- (more than 20 a second: the last of them is kept)
			local e = D.screen[#D.screen]
			if e and e[2] == where and e[3] == prop then e[4] = lit(gp(obj, prop)) return end
		end
		lastChg[key] = t
		cap(D.screen, { T(), where, prop, lit(gp(obj, prop)) }, 8000)
	end
	local function watchPost(o, where)
		if D.pSeen[o] then return end
		D.pSeen[o] = true
		cap(D.post, { at = T(), where = where, tree = snapOf(o, 50) }, 200)
		conn(o.Changed, function(prop) if D.on and prop ~= "Parent" and prop ~= "Name" then chg(o, prop, where) end end)
		conn(o.AncestryChanged, function(_, par) if D.on and par == nil then cap(D.screen, { T(), where, "removed", "" }, 8000) end end)
	end
	-- (3.31) an attribute that changes all the time (MousePosition...): 2 a second at most, the rest counted
	local attrLast = {}
	function D.attrOk(k)
		D.attrN[k] = (D.attrN[k] or 0) + 1
		local t = now()
		if attrLast[k] and t - attrLast[k] < 0.5 then return false end
		attrLast[k] = t
		return true
	end
	-- (3.31) every NPC type's model, as a builder: when it's got its weapon (ServerMeleeModel) or 3s after it's seen
	local function npcModels()
		for m, N in pairs(X.NBS.npcs or {}) do
			local key = m.Name
			if not D.npcSeen[key] and m.Parent then
				N.deepSeen = N.deepSeen or now()
				if m:FindFirstChild("ServerMeleeModel") or now() - N.deepSeen > 3 then
					D.npcSeen[key] = true
					X.job(function()
						cap(D.npcModels, { name = key, at = T(), withWeapon = m:FindFirstChild("ServerMeleeModel") ~= nil, tree = snapOf(m, 8000) }, 30)
					end)
				end
			end
		end
	end
	---------------------------------------------------------------------------------------------------- (3.33) the world
	local Wd = {}
	-- objects sent either way (loot containers, stations, items): what they are, what's in them, a builder
	function Wd.objKids(x)
		local o = {}
		local function walk(n, pre, depth)
			for _, k in n:GetChildren() do
				if #o >= 120 then return end
				local e = { path = pre .. k.Name, class = k.ClassName }
				if k:IsA("ValueBase") then
					local v = gp(k, "Value")
					e.value = typeof(v) == "Instance" and qs("<" .. v:GetFullName() .. ">") or lit(v)
				end
				local at = k:GetAttributes()
				if next(at) then
					local al = {}
					for ak, av in at do al[#al + 1] = ak .. " = " .. lit(av) end
					table.sort(al)
					e.attrs = table.concat(al, ", ")
				end
				o[#o + 1] = e
				if depth < 3 and not k:IsA("BasePart") then walk(k, pre .. k.Name .. ".", depth + 1) end
			end
		end
		walk(x, "", 1)
		return o
	end
	function D.objectsIn(a, n, via)
		if not D.on then return end
		local function one(x)
			if typeof(x) ~= "Instance" or x:IsA("Player") or chOf(x) or x == workspace then return end
			local key = sf(function() return x:GetFullName() end) or tostring(x)
			local O = D.objs[key]
			if O then
				O.n = O.n + 1
				if #O.times < 20 then O.times[#O.times + 1] = { T(), via } end
				return
			end
			if #D.objOrder >= 300 then return end
			O = { key = key, class = x.ClassName, name = x.Name, at = T(), via = via, n = 1, times = { { T(), via } } }
			D.objs[key] = O
			D.objOrder[#D.objOrder + 1] = key
			local at = x:GetAttributes()
			if next(at) then
				local al = {}
				for ak, av in at do al[#al + 1] = ak .. " = " .. lit(av) end
				table.sort(al)
				O.attrs = table.concat(al, ", ")
			end
			if x:IsA("ValueBase") then local v = gp(x, "Value") O.value = typeof(v) == "Instance" and qs("<" .. v:GetFullName() .. ">") or lit(v) end
			X.job(function()
				O.kids = Wd.objKids(x)
				if (x:IsA("Model") or x:IsA("BasePart") or x:IsA("Folder") or x:IsA("Configuration")) and #D.objOrder <= 150 then O.tree = snapOf(x, 3000) end
			end)
		end
		for i = 1, math.min(n or #a, 12) do
			local v = a[i]
			one(v)
			if type(v) == "table" then
				local k2 = 0
				for _, x in pairs(v) do
					k2 = k2 + 1
					if k2 > 40 then break end
					one(x)
					if type(x) == "table" then for _, y in pairs(x) do one(y) end end
				end
			end
		end
	end
	-- prompts (lockpicks, chests, stashes, shops, doors...): each one shown / held / triggered, and its object's model
	function Wd.promptInfo(pp)
		local m = pp:FindFirstAncestorOfClass("Model") or pp.Parent
		local mr = myRoot()
		local pos = sf(function()
			local par = pp.Parent
			return (par:IsA("BasePart") and par.Position) or (par:IsA("Attachment") and par.WorldPosition) or (par:IsA("Model") and par:GetPivot().Position) or nil
		end)
		local e = { path = sp(pp, 5), action = pp.ActionText, object = pp.ObjectText, hold = rd(pp.HoldDuration, 3), key = pp.KeyboardKeyCode.Name,
			dist = rd(pp.MaxActivationDistance, 2), los = pp.RequiresLineOfSight, style = pp.Style.Name, model = m and m.Name or "?",
			from = (pos and mr) and rd((pos - mr.Position).Magnitude, 2) or nil }
		local at = pp:GetAttributes()
		if m then for ak, av in m:GetAttributes() do at["model." .. ak] = av end end
		if next(at) then
			local al = {}
			for ak, av in at do al[#al + 1] = ak .. " = " .. lit(av) end
			table.sort(al)
			e.attrs = table.concat(al, ", ")
		end
		return e, m
	end
	function Wd.promptModel(m, pp)
		if not m then return end
		local key = m.Name .. "|" .. (pp and pp.ActionText or "")
		if D.pmSeen[key] or #D.pModels >= 80 then return end
		D.pmSeen[key] = true
		X.job(function() cap(D.pModels, { key = key, path = sp(m, 5), tree = snapOf(m, 3000) }, 80) end)
	end
	function Wd.promptEv(kind, pp, extra)
		if not D.on or typeof(pp) ~= "Instance" then return end
		local e, m = Wd.promptInfo(pp)
		e.t, e.kind = T(), kind
		if extra then e.extra = extra end
		local keep = kind ~= "shown" and kind ~= "hidden"
		if keep or #D.prompts < 3000 then cap(D.prompts, e, 6000) end
		if keep then Wd.promptModel(m, pp) end
	end
	function Wd.worldScan()
		local n = 0
		for _, d in workspace:GetDescendants() do
			n = n + 1
			if n % 400 == 0 then X.check() end
			if d:IsA("ProximityPrompt") then
				local e, m = Wd.promptInfo(d)
				local key = (e.action or "") .. " | " .. (e.object or "") .. " | " .. e.model
				local W = D.pSummary[key]
				if not W then
					W = { key = key, n = 0, example = e }
					D.pSummary[key] = W
					D.pSumOrder[#D.pSumOrder + 1] = key
					Wd.promptModel(m, d)
				end
				W.n = W.n + 1
			end
		end
		D.worldScanned = T()
	end
	-- your inventory (Backpack) and the values under you (cash, stats...)
	function Wd.invNow()
		local bp = LP:FindFirstChildOfClass("Backpack")
		local items = {}
		local function add(k, where)
			local e = { name = k.Name, class = k.ClassName, where = where }
			if k:IsA("ValueBase") then local v = gp(k, "Value") e.value = typeof(v) == "Instance" and qs("<" .. v:GetFullName() .. ">") or lit(v) end
			local at = k:GetAttributes()
			if next(at) then
				local al = {}
				for ak, av in at do al[#al + 1] = ak .. " = " .. lit(av) end
				table.sort(al)
				e.attrs = table.concat(al, ", ")
			end
			local kids = {}
			for _, c in k:GetChildren() do
				if c:IsA("ValueBase") and #kids < 12 then local v = gp(c, "Value") kids[#kids + 1] = c.Name .. " = " .. (typeof(v) == "Instance" and v.Name or lit(v)) end
			end
			if #kids > 0 then e.kids = table.concat(kids, ", ") end
			items[#items + 1] = e
		end
		if bp then for _, k in bp:GetChildren() do add(k, "Backpack") end end
		local ch = me()
		if ch then for _, k in ch:GetChildren() do if k:IsA("Tool") then add(k, "hands") end end end
		local sig2 = {}
		for _, e in items do sig2[#sig2 + 1] = e.where .. e.name .. (e.value or "") .. (e.attrs or "") .. (e.kids or "") end
		table.sort(sig2)
		local sg = table.concat(sig2, "|")
		if sg ~= D.invSig then
			D.invSig = sg
			cap(D.inv, { T(), items }, 400)
		end
	end
	function Wd.watchValues()
		local function skip(x)
			return x:IsDescendantOf(PG) or (LP:FindFirstChildOfClass("Backpack") and x:IsDescendantOf(LP:FindFirstChildOfClass("Backpack"))) or
				(LP:FindFirstChild("PlayerScripts") and x:IsDescendantOf(LP.PlayerScripts))
		end
		local function hook(x)
			if not x:IsA("ValueBase") or D.vSeen[x] or skip(x) then return end
			D.vSeen[x] = true
			local function put()
				local v = gp(x, "Value")
				cap(D.values, { T(), sp(x, 4), typeof(v) == "Instance" and qs("<" .. v.Name .. ">") or lit(v) }, 6000)
			end
			put()
			conn(x.Changed, function() if D.on then put() end end)
		end
		for _, x in LP:GetDescendants() do pcall(hook, x) end
		conn(LP.DescendantAdded, function(x) if D.on then pcall(hook, x) end end)
		conn(LP.AttributeChanged, function(k) if D.on then cap(D.values, { T(), "Player@" .. k, lit(LP:GetAttribute(k)) }, 6000) end end)
		for k, v in LP:GetAttributes() do cap(D.values, { T(), "Player@" .. k, lit(v) }, 6000) end
	end
	-- every input you make (keys, clicks, taps; touch drags 10 a second): when, where on the screen, whether the game's UI took it
	function Wd.watchInputs()
		local lastMove = 0
		local function put(dir, io, processed)
			local c = cam()
			local vs = c and c.ViewportSize or Vector2.new(1, 1)
			local p = io.Position
			local e = { T(), dir, io.UserInputType.Name, io.KeyCode.Name, rd(p.X / math.max(vs.X, 1), 4), rd(p.Y / math.max(vs.Y, 1), 4), processed and true or false }
			cap(D.inputs, e, 30000)
		end
		conn(UIS.InputBegan, function(io, processed)
			if not D.on or io.UserInputType == Enum.UserInputType.MouseMovement then return end
			put("down", io, processed)
		end)
		conn(UIS.InputEnded, function(io, processed)
			if not D.on or io.UserInputType == Enum.UserInputType.MouseMovement then return end
			put("up", io, processed)
		end)
		conn(UIS.InputChanged, function(io, processed)
			if not D.on or io.UserInputType ~= Enum.UserInputType.Touch then return end
			local t = now()
			if t - lastMove < 0.1 then return end
			lastMove = t
			put("drag", io, processed)
		end)
	end
	-- its data modules, in full: ItemDatabase, CosmeticDatabase, loot / shop / upgrade / minigame tables...
	Wd.DBWORDS = { "database", "item", "loot", "shop", "cosmetic", "price", "upgrade", "quest", "recipe", "minigame", "station", "stash", "rarit", "crate",
		"lootbox", "attachment", "perk", "gear", "throwable", "config", "setting", "data", "stat", "craft", "reward", "level", "rank", "contract", "mission",
		"vendor", "skin", "consumable", "armor", "armour", "ammo", "currency", "store", "product", "pass", "zone", "spawn", "enemy", "npc", "boss", "wave" }
	function Wd.databases()
		local n, chars = 0, 0
		local deep = X.NBS.deep
		for _, d in REP:GetDescendants() do
			if n >= 120 or chars > 4000000 then break end
			if d:IsA("ModuleScript") then
				local low = string.lower(d.Name)
				local par = d.Parent and string.lower(d.Parent.Name) or ""
				local want = false
				for _, w in Wd.DBWORDS do if string.find(low, w, 1, true) or string.find(par, w, 1, true) then want = true break end end
				-- (weapons' own Settings are in the storage file already)
				if want and not (d.Name == "Settings" and (d:IsDescendantOf(REP:FindFirstChild("GunStorage") or d) or d:IsDescendantOf(REP:FindFirstChild("MeleeStorage") or d))) then
					X.check()
					local done, ok, v = false, false, nil
					task.spawn(function() ok, v = pcall(require, d) done = true end)
					local w = 0
					while not done and w < 30 do task.wait(0.1) w = w + 1 end
					local txt
					if not done then txt = qs("didn't return in 3s")
					elseif not ok then txt = qs("couldn't require: " .. tostring(v))
					else
						local okD, dd = pcall(deep, v, 2)
						txt = okD and dd or qs("couldn't write: " .. tostring(dd))
					end
					chars = chars + #txt
					n = n + 1
					cap(D.dbs, { path = sp(d, 6), text = txt }, 120)
				end
			end
		end
		D.dbDone = T()
	end

	---------------------------------------------------------------------------------------------------- start / stop
	function D.start()
		if D.on then return end
		D.on, D.t0 = true, X.NBS.t0 or now()
		D.conns = {}
		D.storage, D.settings, D.weapons, D.anims, D.rems, D.remOrder, D.shots, D.reloads = {}, {}, {}, {}, {}, {}, {}, {}
		D.emits, D.emitOrder, D.bullets, D.bKinds, D.bTpl, D.bTemplates = {}, {}, {}, {}, {}, {}
		D.kinds, D.kindOrder, D.sounds, D.sCount, D.screen, D.post, D.motion, D.you, D.vmToggles = {}, {}, {}, {}, {}, {}, {}, {}, {}
		D.anSeen, D.trSeen, D.bSeen, D.sSeen, D.pSeen = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" }),
			setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
		D.animNames, D.sigs = {}, {}
		D.attrN, D.npcSeen, D.npcModels, D.saves, D.equipped = {}, {}, {}, {}, nil
		D.lighting = {}
		-- (3.33) the world
		D.objs, D.objOrder, D.prompts, D.pModels, D.pmSeen, D.pSummary, D.pSumOrder = {}, {}, {}, {}, {}, {}, {}
		D.inv, D.invSig, D.values, D.vSeen, D.inputs, D.dbs = {}, nil, {}, setmetatable({}, { __mode = "k" }), {}, {}
		D.pr = { queries = {}, tcalls = {}, impulses = {} }
		HK.on = true
		HK.q2 = true
		HK.rets = C.NBReturns ~= false
		X.job(storage)
		-- (3.33) the world: its data modules, its prompts, your inventory / values / inputs
		task.spawn(function() pcall(Wd.databases) end)
		X.job(Wd.worldScan)
		do
			local PPS = game:GetService("ProximityPromptService")
			conn(PPS.PromptShown, function(pp) Wd.promptEv("shown", pp) end)
			conn(PPS.PromptHidden, function(pp) Wd.promptEv("hidden", pp) end)
			conn(PPS.PromptButtonHoldBegan, function(pp) Wd.promptEv("hold began", pp) end)
			conn(PPS.PromptButtonHoldEnded, function(pp) Wd.promptEv("hold ended", pp) end)
			conn(PPS.PromptTriggered, function(pp) Wd.promptEv("triggered", pp) end)
			conn(PPS.PromptTriggerEnded, function(pp) Wd.promptEv("trigger ended", pp) end)
		end
		pcall(Wd.watchValues)
		pcall(Wd.watchInputs)
		pcall(Wd.invNow)
		for _, k in LPROPS do D.lighting[k] = lit(gp(LIGHT, k)) end
		conn(LIGHT.Changed, function(prop) if D.on then chg(LIGHT, prop, "Lighting") end end)
		local function postIn(root, where)
			for _, o in root:GetDescendants() do if POST[o.ClassName] then watchPost(o, where .. "." .. o.Name) end end
			conn(root.DescendantAdded, function(o)
				if D.on and POST[o.ClassName] then
					cap(D.screen, { T(), where .. "." .. o.Name, "added", o.ClassName }, 8000)
					watchPost(o, where .. "." .. o.Name)
				end
			end)
		end
		postIn(LIGHT, "Lighting")
		local function camHooks(c)
			if not c or D.camSeen == c then return end
			D.camSeen = c
			postIn(c, "Camera")
			for _, k in { "FieldOfView", "CameraType", "CameraSubject" } do
				conn(c:GetPropertyChangedSignal(k), function() if D.on then chg(c, k, "Camera") end end)
			end
			for _, d in c:GetDescendants() do
				if d:IsA("Animator") then hookAnimator(d, "viewmodel") elseif d:IsA("Sound") then hookSound(d) end
			end
			conn(c.DescendantAdded, function(d)
				if not D.on then return end
				if d:IsA("Animator") then hookAnimator(d, "viewmodel")
				elseif d:IsA("Sound") then hookSound(d)
				elseif d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Beam") or d:IsA("Trail") then
					conn(d:GetPropertyChangedSignal("Enabled"), function()
						if D.on then cap(D.vmToggles, { T(), sp(d, 4), d.ClassName, d.Enabled, D.lastShot and rd(now() - D.lastShot, 3) or nil }, 4000) end
					end)
				end
				-- (things the game parents to the camera itself: flashes, overlays)
				if d.Parent == c and not d:IsA("Model") then newThing(d, "camera") end
			end)
		end
		camHooks(cam())
		conn(workspace:GetPropertyChangedSignal("CurrentCamera"), function() camHooks(cam()) end)
		-- (you)
		local function hookMe(ch)
			if not ch then return end
			local h = ch:WaitForChild("Humanoid", 10)
			if h then
				local an = h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 5)
				if an then hookAnimator(an, "you") end
				local hp = h.Health
				conn(h.HealthChanged, function(v)
					if not D.on then return end
					local d = hp - v
					hp = v
					if math.abs(d) > 0.01 then
						local lastIn = D.lastIn
						cap(D.you, { T(), d > 0 and "hurt" or "healed", rd(math.abs(d), 2), rd(v, 2), lastIn and lastIn[2] or nil, lastIn and rd(now() - lastIn[1], 3) or nil }, 3000)
					end
				end)
				for _, k in { "WalkSpeed", "JumpPower", "JumpHeight", "CameraOffset", "HipHeight" } do
					conn(h:GetPropertyChangedSignal(k), function() if D.on then cap(D.you, { T(), "humanoid", k, lit(gp(h, k)) }, 3000) end end)
				end
			end
			conn(ch.AttributeChanged, function(k) if D.on and D.attrOk(k) then cap(D.you, { T(), "attr", k, lit(ch:GetAttribute(k)) }, 3000) end end)
			for _, s in ch:GetDescendants() do if s:IsA("Sound") then hookSound(s) end end
			conn(ch.DescendantAdded, function(s) if s:IsA("Sound") then hookSound(s) end end)
		end
		task.spawn(hookMe, me())
		conn(LP.CharacterAdded, hookMe)
		conn(LP.AttributeChanged, function(k) if D.on and D.attrOk(k) then cap(D.you, { T(), "player attr", k, lit(LP:GetAttribute(k)) }, 3000) end end)
		-- (what the server sends: every remote in its folders, every bindable)
		local function hookRemote(re, pre)
			if re:IsA("RemoteEvent") or re.ClassName == "UnreliableRemoteEvent" then
				conn(re.OnClientEvent, function(...)
					if not D.on then return end
					local a = table.pack(...)
					remLog("⇠ ", pre .. re.Name, a, a.n)
					D.lastIn = { now(), pre .. re.Name }
					-- (3.33: a minigame / loot / shop opening - your inventory as it was)
					if string.find(re.Name, "Minigame") or string.find(re.Name, "Loot") or string.find(re.Name, "Shop") or string.find(re.Name, "Stash") then pcall(Wd.invNow) end
				end)
			elseif re:IsA("BindableEvent") then
				conn(re.Event, function(...)
					if not D.on then return end
					local a = table.pack(...)
					remLog("◈ ", pre .. re.Name, a, a.n)
				end)
			end
		end
		for _, pair in { { "GunStorage", "Gun." }, { "MeleeStorage", "Melee." }, { "Events", "" } } do
			local f = REP:FindFirstChild(pair[1])
			if f then
				for _, d in f:GetDescendants() do hookRemote(d, pair[2] .. (d.Parent ~= f and (d.Parent.Name .. ".") or "")) end
			end
		end
		for _, b in REP:GetChildren() do if b:IsA("BindableEvent") then hookRemote(b, "Bindable.") end end
		-- (3.33) the rest of ReplicatedStorage's remotes: loot, shop, stash, stations, inventory, minigames...
		do
			local skip = {}
			for _, nm in { "GunStorage", "MeleeStorage", "Events" } do local f = REP:FindFirstChild(nm) if f then skip[#skip + 1] = f end end
			local function other(d)
				if not (d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent") then return end
				for _, f in skip do if d:IsDescendantOf(f) then return end end
				hookRemote(d, (d.Parent and d.Parent ~= REP and (d.Parent.Name .. ".") or ""))
			end
			for _, d in REP:GetDescendants() do pcall(other, d) end
			conn(REP.DescendantAdded, function(d) if D.on then pcall(other, d) end end)
		end
		-- (bullets: FastCast's cosmetic bullets live in workspace.Debris.Guns)
		task.spawn(function()
			local deb = workspace:WaitForChild("Debris", 10)
			if not deb or not D.on then return end
			local guns = deb:FindFirstChild("Guns")
			if guns then
				for _, p in guns:GetChildren() do watchBullet(p) end
				conn(guns.ChildAdded, watchBullet)
			end
			-- (everything else new in Debris and its folders: effects, shells, holes, blood)
			local function under(f, where)
				conn(f.ChildAdded, function(i)
					if not D.on then return end
					if i:IsA("Folder") then under(i, where .. "." .. i.Name) return end
					newThing(i, where)
					for _, s in i:GetDescendants() do if s:IsA("Sound") then hookSound(s) end end
				end)
				for _, k in f:GetChildren() do if k:IsA("Folder") and k ~= guns then under(k, where .. "." .. k.Name) end end
			end
			under(deb, "Debris")
		end)
		conn(workspace.Terrain.ChildAdded, function(i)
			if not D.on then return end
			newThing(i, "Terrain")
			for _, s in i:GetDescendants() do if s:IsA("Sound") then hookSound(s) end end
			conn(i.DescendantAdded, function(s) if s:IsA("Sound") then hookSound(s) end end)
		end)
		for _, s in SND:GetDescendants() do hookSound(s) end
		conn(SND.DescendantAdded, hookSound)
		conn(workspace.ChildAdded, function(i) if D.on and not i:FindFirstChildOfClass("Humanoid") then newThing(i, "workspace") end end)
		-- (20 a second: the viewmodel from the camera, the camera from your head; what you hold)
		local acc, wacc = 0, 0
		local lastVM, lastCam, lastFov
		conn(RS.RenderStepped, function(dt)
			if not D.on then return end
			acc = acc + dt
			wacc = wacc + dt
			if wacc >= 0.5 then
				wacc = 0
				local s = sig()
				if s ~= D.lastSig then
					D.lastSig = s
					if not D.sigs[s] then
						D.sigs[s] = true
						X.job(takeWeapon, s)
					end
					cap(D.motion, { T(), "holding", D.weaponName() or "?" }, 12000)
				end
				bulletStep()
				pcall(npcModels)
				pcall(Wd.invNow)
			end
			if acc < 0.05 then return end
			acc = 0
			local c = cam()
			if not c then return end
			local vm
			for _, m in c:GetChildren() do
				if m:IsA("Model") then
					if m.PrimaryPart then vm = m break end
					vm = vm or m
				end
			end
			if vm then
				local r = c.CFrame:ToObjectSpace(vm:GetPivot())
				if not lastVM or (r.Position - lastVM.Position).Magnitude > 0.004 or r.LookVector:Dot(lastVM.LookVector) < 0.99999 then
					lastVM = r
					local rx, ry, rz = r:ToOrientation()
					cap(D.motion, { T(), "vm", rd(r.X, 3), rd(r.Y, 3), rd(r.Z, 3), rd(math.deg(rx), 2), rd(math.deg(ry), 2), rd(math.deg(rz), 2) }, 12000)
				end
			end
			local ch = me()
			local head = ch and ch:FindFirstChild("Head")
			if head then
				local r = head.CFrame:ToObjectSpace(c.CFrame)
				if lastCam and (r.Position - lastCam.Position).Magnitude > 0.02 then
					local rx, ry, rz = r:ToOrientation()
					cap(D.motion, { T(), "cam", rd(r.X, 3), rd(r.Y, 3), rd(r.Z, 3), rd(math.deg(rx), 2), rd(math.deg(ry), 2), rd(math.deg(rz), 2) }, 12000)
				end
				lastCam = r
			end
			if c.FieldOfView ~= lastFov then
				lastFov = c.FieldOfView
				cap(D.motion, { T(), "fov", rd(lastFov, 2) }, 12000)
			end
		end)
		-- (UI: the recorder for all of it, and the whole HUD as it is now)
		D.hud = {}
		if X.uiStart and not X.ui.on then pcall(X.uiStart, "nb") D.ownUI = true end
		X.job(function()
			for _, g2 in PG:GetChildren() do
				if (g2:IsA("LayerCollector")) and not X.uiMine(g2) then
					X.check()
					cap(D.hud, { name = g2.Name, class = g2.ClassName, enabled = gp(g2, "Enabled"), tree = snapOf(g2, C.UITreeNodes) }, 80)
				end
			end
		end)
		task.spawn(function()
			while D.on do
				task.wait(60)
				if D.on then pcall(D.save, false) end
			end
		end)
	end
	function D.stop()
		if not D.on then return end
		D.on = false
		for _, c in D.conns do if typeof(c) == "RBXScriptConnection" then pcall(function() c:Disconnect() end) end end
		for p, F in pairs(flights) do endFlight(p, F, "session ended") end
		if D.ownUI and X.uiStop then
			local ok, r = pcall(X.uiStop, "Nightbound session UI")
			if ok then D.uiRec = r end
			D.ownUI = false
		end
		HK.on = Rec.state ~= "idle" or (X.ui and X.ui.on) or false
		HK.q2 = (X.PR and X.PR.on) or false
		HK.rets = false
		-- (written in the background: a few ms a frame)
		task.spawn(function()
			local w = 0
			while D.saving and w < 600 do task.wait(0.1) w = w + 1 end
			pcall(D.save, true)
		end)
	end
	---------------------------------------------------------------------------------------------------- output
	local function treeText(a, tree, ind)
		if not tree then a(ind .. "nil") return end
		a(ind .. "function() return " .. string.gsub(X.treeLua(tree, ind), "^%s+", "") .. " end")
	end
	-- (storage + every weapon's Settings: written once, to its own file, when it's been read)
	function D.storageText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		local deep = X.NBS.deep
		a("-- MoveLogger · Nightbound storage (3.30): every gun / melee / throwable asset and every weapon's Settings, as builders")
		a(X.TREEHEADER)
		a("return {")
		a("\tStorage = { -- every gun / melee / throwable asset in ReplicatedStorage (" .. #D.storage .. ", done at " .. tostring(D.storageDone or "not yet") .. ")")
		for _, s in D.storage do
			a("\t\t{ Path = " .. qs(s.path) .. ", Class = " .. qs(s.class) .. ", Builder =")
			treeText(a, s.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tWeaponSettings = { -- every weapon's Settings module")
		for _, s in D.settings do a("\t\t[" .. qs(s.path) .. "] = " .. (s.ok and deep(s.value, 2) or qs("couldn't require: " .. tostring(s.value))) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function D.text()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		local deep = X.NBS.deep
		a("-- MoveLogger · Nightbound deep session (3.30) · " .. tostring(X.NBS.when) .. " · " .. fn(now() - (D.t0 or now()), 0) .. "s")
		a("-- times: seconds from the session start. Builders: functions returning a fresh copy (N / NS / CS / REF helpers below).")
		a(X.TREEHEADER)
		a("return {")
		local sl = {}
		for _, s in D.saves do sl[#sl + 1] = string.format("{ %s, %s }", fn(s[1], 1), qs(s[2])) end
		a("\tSaves = { " .. table.concat(sl, ", ") .. " }, -- (each save: when, and anything that went wrong)")
		a("\tNPCModels = { -- each NPC type as it looks (with its weapon when it has it)")
		for _, m in D.npcModels do
			a("\t\t{ Name = " .. qs(m.name) .. ", At = " .. fn(m.at, 2) .. ", WithWeapon = " .. tostring(m.withWeapon) .. ", Builder =")
			treeText(a, m.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tAttributeCounts = " .. X.NBS.deep(D.attrN or {}, 1) .. ", -- (how often each of your attributes changed; those changing fast are logged 2 a second)")
		a("\tWeaponsHeld = { -- each time what you held changed: the viewmodel (FromCamera = its pivot from your camera) and the gun on your character")
		for _, w in D.weapons do
			a(string.format("\t\t{ At = %s, Weapon = %s, Signature = %s,", fn(w.at, 2), qs(w.name or "?"), qs(w.key)))
			a("\t\t\tViewModels = {")
			for _, v in w.viewmodels do
				a("\t\t\t\t{ Name = " .. qs(v.name) .. ", FromCamera = " .. (v.fromCamera and X.lit(v.fromCamera) or "nil") .. ", Builder =")
				treeText(a, v.tree, "\t\t\t\t\t")
				a("\t\t\t\t},")
			end
			a("\t\t\t},")
			a("\t\t\tThirdPerson = {")
			for _, x in w.third do
				a(string.format("\t\t\t\t{ Name = %s, Class = %s, Hand = %s, Limb = %s, FromLimb = %s, FromRoot = %s, Joint = %s, Builder =", qs(x.name), qs(x.class), qs(x.hand or ""),
					qs(x.limb or ""), x.fromLimb and X.lit(x.fromLimb) or "nil", x.fromRoot and X.lit(x.fromRoot) or "nil",
					x.joint and string.format("{ Class = %s, Part0 = %s, Part1 = %s, C0 = %s, C1 = %s }", qs(x.joint.class), qs(x.joint.part0), qs(x.joint.part1),
						x.joint.c0 and X.lit(x.joint.c0) or "nil", x.joint.c1 and X.lit(x.joint.c1) or "nil") or "nil"))
				treeText(a, x.tree, "\t\t\t\t\t")
				a("\t\t\t\t},")
			end
			a("\t\t\t},")
			if w.holsters then a("\t\t\tHolsters =") treeText(a, w.holsters, "\t\t\t\t") a("\t\t\t,") end
			a("\t\t},")
		end
		a("\t},")
		a("\tAnimations = { -- { At, Where, Id, Name (from the Settings), Speed, Length, Looped, Priority, Weapon, StoppedAfter, Markers = { { name, time in it, param } } }")
		for _, e in D.anims do
			local mk = {}
			for _, m in e.marks do mk[#mk + 1] = string.format("{ %s, %s%s }", qs(m[1]), fn(m[2], 3), m[3] and (", " .. qs(m[3])) or "") end
			a(string.format("\t\t{ %s, %q, \"rbxassetid://%s\", %s, %s, %s, %s, %q, %s, %s, { %s } },", fn(e.t, 3), e.where, e.id, qs(e.name or ""), fn(e.speed, 3), fn(e.length, 3),
				tostring(e.looped), e.prio, qs(e.weapon or "?"), e.stopped and fn(e.stopped, 3) or "nil", table.concat(mk, ", ")))
		end
		a("\t},")
		a("\tMotion = { -- { At, \"vm\", x, y, z, pitch, yaw, roll } viewmodel from the camera · { At, \"cam\", ... } camera from your head · { At, \"fov\", fov } · { At, \"holding\", weapon }")
		local ml = {}
		for _, m in D.motion do
			local o = {}
			for i2, v in m do o[i2] = type(v) == "string" and qs(v) or fn(v, 3) end
			ml[#ml + 1] = "{ " .. table.concat(o, ", ") .. " }"
			if #ml >= 12 then a("\t\t" .. table.concat(ml, ", ") .. ",") ml = {} end
		end
		if #ml > 0 then a("\t\t" .. table.concat(ml, ", ") .. ",") end
		a("\t},")
		a("\tShots = { -- { At, Weapon, Spread (degrees off where you looked), From (where it started, from the camera) }")
		for _, s in D.shots do a(string.format("\t\t{ %s, %s, %s, %s },", fn(s.t, 3), qs(s.weapon or "?"), s.spread and fn(s.spread, 3) or "nil", s.from and X.lit(s.from) or "nil")) end
		a("\t},")
		local rl = {}
		for _, r in D.reloads do rl[#rl + 1] = string.format("{ %s, %s }", fn(r[1], 3), qs(r[2] or "?")) end
		a("\tReloads = { " .. table.concat(rl, ", ") .. " },")
		a("\tRemotes = { -- ⇢ you sent · ⇠ the server sent · ◈ a bindable fired: { At, args in full } (first 150 of each), N = how many in all")
		for _, k in D.remOrder do
			local R = D.rems[k]
			a(string.format("\t\t[%s] = { N = %d, List = {", qs(k), R.n))
			for _, e in R.list do a(string.format("\t\t\t{ %s, %s },", fn(e[1], 3), qs(e[2]))) end
			a("\t\t} },")
		end
		a("\t},")
		a("\tBullets = {")
		a("\t\tKinds = " .. deep(D.bKinds, 1) .. ",")
		a("\t\tTemplates = {")
		for _, b in D.bTemplates do a("\t\t\t{ Name = " .. qs(b.name) .. ", Builder =") treeText(a, b.tree, "\t\t\t\t") a("\t\t\t},") end
		a("\t\t},")
		a("\t\tFlights = { -- Mine = right after your shot, near you; Path = { { t, x, y, z } }; Drop = below the straight line at the end")
		for _, F in D.bullets do
			local pl = {}
			for _, p in F.path do pl[#pl + 1] = string.format("{ %s, %s, %s, %s }", fn(p[1], 3), fn(p[2], 2), fn(p[3], 2), fn(p[4], 2)) end
			a(string.format("\t\t\t{ At = %s, Name = %s, Mine = %s, Weapon = %s, FromCamera = %s, Duration = %s, Distance = %s, Speed = %s, Drop = %s, Ended = %s, Path = { %s } },",
				fn(F.at, 3), qs(F.name), tostring(F.mine), qs(F.weapon or "?"), fn(F.fromCamera or 0, 2), F.dur and fn(F.dur, 3) or "nil", F.dist and fn(F.dist, 2) or "nil",
				F.speed and fn(F.speed, 1) or "nil", F.drop and fn(F.drop, 3) or "nil", qs(F.ended or "flying"), table.concat(pl, ", ")))
		end
		a("\t\t},")
		a("\t},")
		a("\tEffects = { -- each new kind of thing (where, class, name): how many, how long they lasted, where (distance, from the camera, after your last shot), builders of the first 3")
		for _, k in D.kindOrder do
			local K = D.kinds[k]
			local wl = {}
			for _, w in K.where do wl[#wl + 1] = string.format("{ %s, %s, %s }", fn(w[1], 2), X.lit(w[2]) or "nil", w[3] and fn(w[3], 3) or "nil") end
			local ll = {}
			for _, l in K.life do ll[#ll + 1] = fn(l, 3) end
			a(string.format("\t\t[%s] = { N = %d, Lifetimes = { %s }, Where = { %s }, Builders = {", qs(k), K.n, table.concat(ll, ", "), table.concat(wl, ", ")))
			for _, tr in K.snaps do treeText(a, tr, "\t\t\t") a("\t\t\t,") end
			a("\t\t} },")
		end
		a("\t},")
		a("\tEmits = { -- :Emit(n) calls: { At, n, after your last shot } (first 40 of each emitter), Total, Builder")
		for _, k in D.emitOrder do
			local E = D.emits[k]
			local tl = {}
			for _, x in E.times do tl[#tl + 1] = string.format("{ %s, %s, %s }", fn(x[1], 3), fn(x[2]), x[3] and fn(x[3], 3) or "nil") end
			a(string.format("\t\t[%s] = { N = %d, Total = %s, Times = { %s }, Builder =", qs(k), E.n, fn(E.total), table.concat(tl, ", ")))
			treeText(a, E.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tViewmodelToggles = { -- { At, Path, Class, Enabled, after your last shot } (muzzle flashes, lights)")
		for _, x in D.vmToggles do a(string.format("\t\t{ %s, %s, %q, %s, %s },", fn(x[1], 3), qs(x[2]), x[3], tostring(x[4]), x[5] and fn(x[5], 3) or "nil")) end
		a("\t},")
		local lt = {}
		for k, v in D.lighting do lt[#lt + 1] = k .. " = " .. v end
		table.sort(lt)
		a("\tLighting = { " .. table.concat(lt, ", ") .. " },")
		a("\tPostEffects = { -- Lighting's and the camera's, as they were when first seen")
		for _, p in D.post do a("\t\t{ At = " .. fn(p.at, 3) .. ", Where = " .. qs(p.where) .. ", Builder =") treeText(a, p.tree, "\t\t\t") a("\t\t},") end
		a("\t},")
		a("\tScreenChanges = { -- { At, What, Property, Value } (Lighting, post effects, the camera's FOV / type / subject)")
		for _, x in D.screen do a(string.format("\t\t{ %s, %s, %s, %s },", fn(x[1], 3), qs(x[2]), qs(x[3]), x[4] or "nil")) end
		a("\t},")
		a("\tSounds = { -- { At, Id, Name, Path, Volume, Pitch, Distance from the camera, after your last shot } (first 25 of each id)")
		for _, s in D.sounds do
			a(string.format("\t\t{ %s, \"rbxassetid://%s\", %s, %s, %s, %s, %s, %s },", fn(s[1], 3), s[2], qs(s[3]), qs(s[4]), fn(s[5], 3), fn(s[6], 3), s[7] and fn(s[7], 1) or "nil",
				s[8] and fn(s[8], 3) or "nil"))
		end
		a("\t},")
		a("\tSoundCounts = " .. deep(D.sCount, 1) .. ",")
		a("\tYou = { -- { At, \"hurt\"/\"healed\", amount, health, the last remote the server sent, how long before } · { At, \"attr\"/\"humanoid\", name, value }")
		for _, x in D.you do
			local o = {}
			for i2, v in x do o[i2] = type(v) == "string" and qs(v) or (type(v) == "number" and fn(v, 3) or tostring(v)) end
			a("\t\t{ " .. table.concat(o, ", ") .. " },")
		end
		a("\t},")
		-- (3.33) the game's own queries / animation calls / impulses during the session
		pcall(X.prExtraOut, a, D.pr or {}, function(x) return fn(x, 3) end)
		a("\tHUD = { -- every ScreenGui in your PlayerGui when the session started, exactly")
		for _, h in D.hud or {} do
			a("\t\t{ Name = " .. qs(h.name) .. ", Class = " .. qs(h.class) .. ", Enabled = " .. tostring(h.enabled) .. ", Builder =")
			treeText(a, h.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	-- (3.33) the world file: databases, prompts, objects, inventory, values, inputs, what the server answered
	function D.worldText()
		local L = {}
		local function a(s2) L[#L + 1] = s2 if #L % 64 == 0 then X.breathe() end end
		local function o(x) return x and qs(x) or "nil" end
		a("-- MoveLogger · Nightbound world (3.33) · " .. tostring(X.NBS.when) .. " · " .. fn(now() - (D.t0 or now()), 0) .. "s")
		a("-- times: seconds from the session start (the same clock as the _assets file: its Remotes, Animations, Sounds line up with these)")
		a(X.TREEHEADER)
		a("return {")
		a("\tDatabases = { -- its data modules (items, cosmetics, loot boxes, shops, upgrades, minigames, configs...) as they returned, in full (" .. #(D.dbs or {}) .. ", done at " .. tostring(D.dbDone or "not yet") .. ")")
		for _, d in D.dbs or {} do a("\t\t[" .. qs(d.path) .. "] = " .. d.text .. ",") end
		a("\t},")
		a("\tPromptsInTheWorld = { -- every ProximityPrompt in the map when the session began (scanned at " .. tostring(D.worldScanned or "not yet") .. "): ActionText | ObjectText | its model, how many, one example")
		for _, k in D.pSumOrder or {} do
			local W = D.pSummary[k]
			local e = W.example
			a(string.format("\t\t{ Key = %s, N = %d, Hold = %s, KeyCode = %q, Distance = %s, LineOfSight = %s, Style = %q, Example = %s, Attributes = %s },", qs(k), W.n, fn(e.hold, 3), e.key,
				fn(e.dist, 2), tostring(e.los), e.style, qs(e.path), o(e.attrs)))
		end
		a("\t},")
		a("\tPrompts = { -- each prompt shown / hidden / held / triggered: { At, What, Action, Object, Hold, Key, Model, From (studs from you), Path, Attributes }")
		for _, e in D.prompts or {} do
			a(string.format("\t\t{ %s, %q, %s, %s, %s, %q, %s, %s, %s, %s },", fn(e.t, 3), e.kind, qs(e.action), qs(e.object), fn(e.hold, 3), e.key, qs(e.model),
				e.from and fn(e.from, 2) or "nil", qs(e.path), o(e.attrs)))
		end
		a("\t},")
		a("\tPromptModels = { -- the object behind each kind of prompt used (chest, lock, stash, station...), as a builder")
		for _, m in D.pModels or {} do
			a("\t\t{ Key = " .. qs(m.key) .. ", Path = " .. qs(m.path) .. ", Builder =")
			if m.tree then a("\t\t\tfunction() return " .. string.gsub(X.treeLua(m.tree, "\t\t\t"), "^%s+", "") .. " end") else a("\t\t\tnil") end
			a("\t\t},")
		end
		a("\t},")
		a("\tObjects = { -- every object (not a character) sent to you or by you: loot containers, stations, items... its attributes, what's in it, when / on what remote")
		for _, k in D.objOrder or {} do
			local O = D.objs[k]
			local tl = {}
			for _, x in O.times do tl[#tl + 1] = string.format("{ %s, %s }", fn(x[1], 3), qs(x[2])) end
			a(string.format("\t\t[%s] = { Class = %q, Name = %s, N = %d, Value = %s, Attributes = %s, Times = { %s },", qs(k), O.class, qs(O.name), O.n, O.value or "nil", o(O.attrs), table.concat(tl, ", ")))
			a("\t\t\tInside = {")
			for _, e in O.kids or {} do a(string.format("\t\t\t\t{ %s, %q, %s, %s },", qs(e.path), e.class, e.value or "nil", o(e.attrs))) end
			a("\t\t\t},")
			if O.tree then a("\t\t\tBuilder = function() return " .. string.gsub(X.treeLua(O.tree, "\t\t\t"), "^%s+", "") .. " end,") end
			a("\t\t},")
		end
		a("\t},")
		a("\tInventory = { -- your Backpack (and what's in your hands) each time it changed: { At, { { Name, Class, Where, Value, Attributes, Inside } } }")
		for _, x in D.inv or {} do
			local il = {}
			for _, e in x[2] do il[#il + 1] = string.format("{ %s, %q, %q, %s, %s, %s }", qs(e.name), e.class, e.where, e.value or "nil", o(e.attrs), o(e.kids)) end
			a("\t\t{ " .. fn(x[1], 3) .. ", { " .. table.concat(il, ", ") .. " } },")
		end
		a("\t},")
		a("\tValues = { -- every value under you (cash, stats, data...) and your player attributes, at the start and each change: { At, Path, Value }")
		for _, x in D.values or {} do a(string.format("\t\t{ %s, %s, %s },", fn(x[1], 3), qs(x[2]), x[3] or "nil")) end
		a("\t},")
		a("\tInputs = { -- every input: { At, down / up / drag, Type, Key, X, Y (0-1 of the screen), the game's UI took it } (minigame timing: line up with Remotes / UI)")
		do
			local row = {}
			for _, e in D.inputs or {} do
				row[#row + 1] = string.format("{ %s, %q, %q, %q, %s, %s, %s }", fn(e[1], 3), e[2], e[3], e[4], fn(e[5], 4), fn(e[6], 4), tostring(e[7]))
				if #row >= 6 then a("\t\t" .. table.concat(row, ", ") .. ",") row = {} end
			end
			if #row > 0 then a("\t\t" .. table.concat(row, ", ") .. ",") end
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function D.save(final)
		if not D.t0 or typeof(writefile) ~= "function" then return end
		-- (3.31: one save at a time - a long one isn't started over by the next)
		if D.saving then return end
		D.saving = true
		local okAll, eAll = pcall(D.saveNow, final)
		D.saving = false
		if not okAll then
			cap(D.saves, { T(), "save: " .. tostring(eAll) }, 200)
			if toast then toast("Deep session save failed: " .. string.sub(tostring(eAll), 1, 120)) end
		end
	end
	function D.saveNow(final)
		if D.storageDone and not D.storageSaved then
			local okS, ts = X.build(D.storageText)
			if okS and ts then D.storageSaved = pcall(writefile, "MoveLogger_nightbound_storage.txt", ts) end
		end
		local ok, txt = X.build(D.text)
		local note = "ok"
		-- (3.33) the world file
		do
			local okW, tw = X.build(D.worldText)
			if okW and tw then
				local okF, eF = pcall(writefile, "MoveLogger_nightbound_world.txt", tw)
				if not okF then note = "world: writefile: " .. tostring(eF) end
			else
				note = "world: " .. tostring(tw)
			end
		end
		if ok and txt then
			local okW, eW = pcall(writefile, "MoveLogger_nightbound_assets.txt", txt)
			if not okW then note = "assets: writefile: " .. tostring(eW) end
		else
			note = "assets: " .. tostring(txt)
			-- (what's been gathered must still get out: a plain dump of the status)
			pcall(writefile, "MoveLogger_nightbound_assets_error.txt", "-- the write-up failed at " .. fn(T(), 1) .. "s: " .. tostring(txt))
		end
		-- (the UI: the recorder's own write-up - all of it so far, or the finished one)
		local U = X.ui
		local r = D.uiRec
		if not r and U and U.on then
			r = { index = 0, name = "Nightbound session UI (so far)", when = os.date("%Y-%m-%d %H:%M:%S"), duration = os.clock() - U.t0, events = U.ev, popups = U.popups,
				viewports = U.viewports, anims = U.anims, changes = U.nchg, placeId = game.PlaceId, game = GAME.name }
		end
		if r and X.Out and X.Out.ui then
			local ok2, t2 = X.build(X.Out.ui, r)
			if ok2 and t2 then
				local okW, eW = pcall(writefile, "MoveLogger_nightbound_ui.txt", t2)
				if not okW then note = note .. " · ui: writefile: " .. tostring(eW) end
			else
				note = note .. " · ui: " .. tostring(t2)
			end
		end
		cap(D.saves, { T(), note }, 200)
		if note ~= "ok" and toast then toast("Deep session save problem: " .. string.sub(note, 1, 120)) end
		if final and toast then toast("Deep session saved → MoveLogger_nightbound_assets / _ui / _storage / _world .txt") end
	end
end


-- (3.37) POWDER ------------------------------------------------------------------------------------------------------------
-- Powder (Napoleonic zombie survival): characters in workspace.Players, the server's zombies in workspace.Zombies (agents:
-- an invisible root + hitboxes, a "Zombie" humanoid, a State value, attribute Type), drawn here by
-- ReplicatedFirst.ZombieReplication as models in the camera (each with an "Orig" pointing at its agent). Rounds in
-- ReplicatedStorage.GameStates. Weapons are Tools (tagged BaseTool) with their own RemoteEvent / UnreliableRemoteEvent /
-- StrikeEvent, a Configuration (attributes), Animations, ShotsLoaded / ReloadStage, a ModelReference and a HandleWeldRef.
-- The server sends effects on Remotes.Tracers (shooter?, start, finish, {Miss...}), Remotes.EmitParticles (kind,
-- emitters, position), Remotes.Gib (who, zombie, part, position, normal), CameraShake, PlayGrabAnim, PlayerDied...
X.PWFX = { Tracers = true, EmitParticles = true, Gib = true, StuckGrenade = true, FadeInBeams = true, Lightning = true, PlayServerSound = true,
	PlayServerSoundInstance = true, HighlightHit = true, ClearRagdolls = true }
X.PWHIT = { PlayerDied = true, HealNotify = true, PlayGrabAnim = true }
X.PWCAM = { CameraShake = true }
function X.pwHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	GAME.outRemotes = GAME.outRemotes or setmetatable({}, { __mode = "k" })
	local rm = REP:FindFirstChild("Remotes")
	local function claim(re)
		if not (re:IsA("RemoteEvent") or re.ClassName == "UnreliableRemoteEvent") then return end
		local nm = re.Name
		GAME.remoteFn[re] = function(l, n)
			local a = { n = n, table.unpack(l, 1, n) }
			if X.PWFX[nm] then return X.namedFx("Remotes", nm, a, "server") end
			local cat = X.PWHIT[nm] and "HIT" or (X.PWCAM[nm] and "CAMERA" or "REMOTE")
			return X.pktLog(nm, a, cat, "Remotes.")
		end
	end
	if rm then
		for _, d in rm:GetChildren() do pcall(claim, d) end
		rm.ChildAdded:Connect(function(d) pcall(claim, d) end)
	end
	-- (what you send: every remote in ReplicatedStorage and every tool's own)
	for _, d in REP:GetDescendants() do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then GAME.outRemotes[d] = true end
	end
	REP.DescendantAdded:Connect(function(d)
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then GAME.outRemotes[d] = true end
	end)
	local function toolRemotes(t)
		for _, d in t:GetDescendants() do
			if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then GAME.outRemotes[d] = true end
		end
	end
	local function watchHolder(h)
		if not h then return end
		for _, t in h:GetChildren() do if t:IsA("Tool") then pcall(toolRemotes, t) end end
		h.ChildAdded:Connect(function(t) if t:IsA("Tool") then task.defer(function() pcall(toolRemotes, t) end) end end)
	end
	task.spawn(function() watchHolder(LP:WaitForChild("Backpack", 20)) end)
	if LP.Character then watchHolder(LP.Character) end
	LP.CharacterAdded:Connect(watchHolder)
	LP.ChildAdded:Connect(function(c) if c:IsA("Backpack") then watchHolder(c) end end)
	if C.PWAuto then task.delay(4, function() pcall(X.PWS.start) if X.paintSes then pcall(X.paintSes) end end) end
end

-- POWDER SESSION -----------------------------------------------------------------------------------------------------------
-- Log while you play (Record tab → "Session"; on by itself in Powder if Settings → "Powder: session on join").
-- Files, every 60s and when it stops (executor writefile; the main one is also copied when it stops):
--   MoveLogger_powder.txt          rounds (every GameStates value / workspace attribute / round sound over time, zombies and
--                                  players alive each second, each round's spawns: how many, which kinds, how fast) and
--                                  the zombies: per kind (Normal / Fast / Sapper / Crawler...) - health, walk speed, real
--                                  speed in each state, how long each state lasts and what follows it, each action state
--                                  (Claw / Attack / Swing / Grab / Eat...) with its range, wind-up to the damage, damage,
--                                  who; how they die (what hit them, how long they lived), their drawn model (builder),
--                                  which animation plays in each state, their sounds; and every zombie's own timeline
--   MoveLogger_powder_players.txt  everyone (you and your teammates): class / regiment / attributes, what they hold and
--                                  draw / holster, every animation they play (named from the tools' Animations), shots
--                                  (from the server's tracers: from where, how far, hit or miss), gore they caused,
--                                  particles, sounds, health, deaths, respawns, where they were (1 a second), scores
--   MoveLogger_powder_weapons.txt  your tools: Configuration (every attribute), Animations, ShotsLoaded / ReloadStage over
--                                  time, the weapon model as a builder, its grip (HandleWeld C0 / C1) and holster; all
--                                  you send on them (Fire with the mouse position and the server time it seeds its spread
--                                  with, Reload, Swing, HitZombieZM...) and all they answer; your animations with their
--                                  markers (Ignite, PourPowder, ram, clawLeft...); your shots (spread vs where you looked);
--                                  the camera from your head, the weapon from the camera and FOV 20 a second while armed
--   MoveLogger_powder_world.txt    GameStates, workspace attributes, every Configuration in ReplicatedStorage (all the
--                                  game's weapons' stats), its data modules in full, each zombie kind's module and its
--                                  animation list, your player folders (Options, Stats...), the map (spawns, objectives)
--   MoveLogger_powder_events.txt   everything the server sent (every remote, by name, args in full) and you sent, in order
--   MoveLogger_powder_ui.txt       the UI recorder for all of it: the HUD as builders, every popup / change / tween
X.PWS = { on = false }
-- (unloading the logger stops it and saves)
Self.pwsRestore = function() if X.PWS.on then X.PWS.stop() end end
do
	local S = X.PWS
	local U = {} -- (helpers, in one table - few locals here)
	local function T() return rd(now() - (S.t0 or now()), 3) end
	local function cap(list, x, n) if #list < n then list[#list + 1] = x return true end return false end
	local function conn(sig, f) local c = sig:Connect(f) S.conns[#S.conns + 1] = c return c end
	local function deep(v, d) return X.NBS.deep(v, d) end
	local function lit(v) return X.lit(v) or qs(ser(v)) end
	function U.stat(list)
		if not list or #list == 0 then return "nil" end
		local mn, mx, sum = math.huge, -math.huge, 0
		for _, x in list do mn = math.min(mn, x) mx = math.max(mx, x) sum = sum + x end
		return string.format("{ Min = %s, Avg = %s, Max = %s, N = %d }", fn(mn, 3), fn(sum / #list, 3), fn(mx, 3), #list)
	end
	function U.snapOf(root, nodes)
		local ok, tree = pcall(X.snap, root, { n = C.TreeNodes - (nodes or 1500) })
		return ok and tree or nil
	end
	function U.v3(v) return typeof(v) == "Vector3" and string.format("{%s, %s, %s}", fn(v.X, 2), fn(v.Y, 2), fn(v.Z, 2)) or "nil" end
	function U.args(a, n, lim)
		local o = {}
		for i = 1, (n or a.n or #a) do o[i] = ser(a[i]) end
		return string.sub(table.concat(o, ", "), 1, lim or 600)
	end
	function U.inc(t, k, n) t[k] = (t[k] or 0) + (n or 1) end
	local ACTIONLESS = { Idle = true, FollowPath = true, Getup = true, Spawn = true, Stunned = true, Bewildered = true, Pushed = true, Dead = true,
		Ragdoll = true, Ragdolled = true, PursueTarget = true, Blocked = true, Parried = true, BraceBlock = true }
	function U.isAction(st) return st and not ACTIONLESS[st] and not string.find(st, "^Wander") and not string.find(st, "Stun") end
	S.MARKERS = { "step", "Ignite", "scuff", "Step", "Speak", "Sound", "swab", "ram", "cartPlace", "cartEquip", "bite", "StopLook", "Match", "Look", "Load",
		"HandCartOff", "HandCart", "Footstep", "FixBayonet", "CartOff", "Bullet", "Blood", "vomitStart", "vomitEnd", "clawRight", "clawLeft", "TorchDrop",
		"ThrowL", "Shot", "RotateCylinder", "RipCart", "PourPowder", "PlayLoop", "Plant", "PanPowder", "OpenCylinder", "LoadTarBottle", "LoadGrenade",
		"LoadCartridge", "FireGrenade", "Eject", "CloseCylinder", "CartridgeStart", "Hit", "Swing", "Fire", "Equip", "Unequip", "Release", "Throw" }

	-------------------------------------------------------------------------------------------------- characters
	function U.players() return workspace:FindFirstChild("Players") end
	function U.charOf(i)
		local f = U.players()
		local x = i
		while x and x ~= workspace and x ~= game do
			if x.Parent == f or (x:IsA("Model") and P:GetPlayerFromCharacter(x)) then return x end
			x = x.Parent
		end
		return nil
	end
	function U.nameOf(ch) local pl = ch and P:GetPlayerFromCharacter(ch) return pl and pl.Name or (ch and ch.Name) or "?" end
	-- (the nearest living player to a point)
	function U.nearest(pos)
		local best, bd
		for _, pl in P:GetPlayers() do
			local ch = pl.Character
			local r = ch and ch:FindFirstChild("HumanoidRootPart")
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			if r and h and h.Health > 0 then
				local d = (r.Position - pos).Magnitude
				if not bd or d < bd then best, bd = pl, d end
			end
		end
		return best, bd
	end
	-- (each animation id → its name: every tool's Animations folder and the zombies' animation folders)
	function U.animName(id)
		if not id then return nil end
		local n = S.animNames[id]
		if n then return n end
		return nil
	end
	function U.learnAnims(root, prefix)
		for _, a in root:GetDescendants() do
			if a:IsA("Animation") then
				local id = aid(a.AnimationId)
				if id and not S.animNames[id] then S.animNames[id] = prefix .. "/" .. sp(a, 2) end
			end
		end
	end

	-------------------------------------------------------------------------------------------------- rounds
	function U.round(what, value, extra)
		local e = { T(), what, value }
		if extra then e[4] = extra end
		cap(S.rounds, e, 20000)
	end
	function U.watchValues(root, prefix)
		for _, v in root:GetDescendants() do
			if v:IsA("ValueBase") then
				conn(v.Changed, function()
					if not S.on then return end
					local ok, val = pcall(function() return v.Value end)
					U.round(prefix .. sp(v, 3), ok and (typeof(val) == "Instance" and sp(val, 4) or ser(val)) or "?")
					if v.Name == "RoundNumber" then U.newRound(val) end
				end)
			end
		end
		conn(root.DescendantAdded, function(v)
			if S.on and v:IsA("ValueBase") then U.round(prefix .. sp(v, 3), "+ added") end
		end)
	end
	function U.newRound(n)
		local R = S.curRound
		if R then R.to = T() R.endAlive = S.zAlive end
		R = { n = n, from = T(), spawns = 0, kinds = {}, spawnTimes = {}, deaths = 0, playerDeaths = 0, damageTaken = 0, maxAlive = 0 }
		S.curRound = R
		cap(S.roundList, R, 500)
	end

	-------------------------------------------------------------------------------------------------- zombies
	function U.zType(kind)
		local Z = S.ztypes[kind]
		if Z then return Z end
		Z = { kind = kind, seen = 0, hp = {}, ws = {}, speed = {}, stateN = {}, stateDur = {}, trans = {}, actions = {}, deaths = 0, life = {},
			killedBy = {}, killedWith = {}, spawnDist = {}, attrs = {}, anims = {}, sounds = {}, hits = {}, visual = nil }
		S.ztypes[kind] = Z
		S.zorder[#S.zorder + 1] = kind
		return Z
	end
	function U.zev(A, kind, text, extra)
		local e = { T(), kind, text }
		if extra then e[4] = extra end
		cap(A.ev, e, 160)
	end
	function U.track(agent)
		if S.agents[agent] or not agent:IsA("Model") then return end
		local root = agent:FindFirstChild("HumanoidRootPart") or agent.PrimaryPart
		local hum = agent:FindFirstChildOfClass("Humanoid")
		local stv = agent:FindFirstChild("State")
		local kind = tostring(agent:GetAttribute("Type") or agent.Name)
		local Z = U.zType(kind)
		Z.seen = Z.seen + 1
		S.zSeen = S.zSeen + 1
		local A = { agent = agent, kind = kind, Z = Z, root = root, hum = hum, born = now(), bornT = T(), ev = {}, id = S.zSeen, conns = {}, speeds = {},
			state = stv and stv.Value or "?", stateAt = now(), hp = hum and hum.Health or 0 }
		S.agents[agent] = A
		if #S.zlog < 600 then S.zlog[#S.zlog + 1] = A else A.ev = {} A.noLog = true end
		local function add(c) A.conns[#A.conns + 1] = c end
		-- (what it is)
		if hum then
			cap(Z.hp, rd(hum.MaxHealth, 2), 400)
			cap(Z.ws, rd(hum.WalkSpeed, 2), 400)
			if not Z.hum then Z.hum = { MaxHealth = hum.MaxHealth, WalkSpeed = hum.WalkSpeed, HipHeight = hum.HipHeight, RigType = hum.RigType.Name, Name = hum.Name, JumpPower = hum.JumpPower } end
		end
		for k, v in agent:GetAttributes() do U.inc(Z.attrs, k .. " = " .. tostring(v)) end
		if not Z.agentTree then Z.agentTree = U.snapOf(agent, 400) end
		local pos = root and root.Position
		if pos then
			local pl, d = U.nearest(pos)
			cap(Z.spawnDist, rd(d or -1, 1), 400)
			A.spawn = pos
			U.zev(A, "spawn", "at " .. U.v3(pos) .. (pl and (", " .. fn(d, 1) .. " studs from " .. pl.Name) or ""))
		end
		local R = S.curRound
		if R then R.spawns = R.spawns + 1 U.inc(R.kinds, kind) cap(R.spawnTimes, rd(T() - R.from, 2), 600) end
		-- (its state: the server's decision - each change with who it's after)
		if stv then
			add(stv.Changed:Connect(function(v)
				if not S.on then return end
				local was, dur = A.state, now() - A.stateAt
				A.state, A.stateAt = v, now()
				Z.stateDur[was] = Z.stateDur[was] or {}
				cap(Z.stateDur[was], rd(dur, 3), 600)
				U.inc(Z.stateN, v)
				U.inc(Z.trans, was .. " → " .. v)
				local pl, d = U.nearest(root and root.Position or Vector3.zero)
				if U.isAction(v) then
					local act = Z.actions[v]
					if not act then act = { n = 0, range = {}, windup = {}, dmg = {}, victims = {}, missed = 0, dur = {} } Z.actions[v] = act end
					act.n = act.n + 1
					cap(act.range, rd(d or -1, 2), 600)
					A.pending = { state = v, at = now(), target = pl and pl.Name, act = act, dist = d }
				end
				if U.isAction(was) and A.pending and A.pending.state == was then
					cap(A.pending.act.dur, rd(dur, 3), 600)
					if not A.pending.landed then A.pending.act.missed = A.pending.act.missed + 1 end
				end
				U.zev(A, "state", was .. " → " .. v, { dist = d and rd(d, 1), target = pl and pl.Name, speed = root and rd((root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude, 1) })
				pcall(U.zGrab, A, was, v, pl, d)
				pcall(U.buildState, A, was, v)
			end))
		end
		add(agent.AttributeChanged:Connect(function(k)
			if not S.on then return end
			local v = agent:GetAttribute(k)
			U.inc(Z.attrs, k .. " = " .. (typeof(v) == "Vector3" and "Vector3" or tostring(v)))
			U.zev(A, "attr", k .. " = " .. (typeof(v) == "Vector3" and U.v3(v) or tostring(v)))
			if k == "WepHitDirection" or k == "WepHitPos" then A.lastHit = A.lastHit or {} A.lastHit[k] = typeof(v) == "Vector3" and U.v3(v) or tostring(v) end
		end))
		if hum then
			add(hum.HealthChanged:Connect(function(hp)
				if not S.on then return end
				local diff = A.hp - hp
				A.hp = hp
				if diff > 0.01 then
					local who, with = U.lastHitter(agent)
					cap(Z.hits, rd(diff, 2), 800)
						if A.inBuild then pcall(U.buildDmg, A, diff) end
					U.zev(A, "damaged", "−" .. fn(diff, 1) .. (who and (" by " .. who) or "") .. (with and (" (" .. with .. ")") or ""), { hp = rd(hp, 1) })
				end
			end))
			add(hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
				if S.on then cap(Z.ws, rd(hum.WalkSpeed, 2), 400) U.zev(A, "walkspeed", fn(hum.WalkSpeed, 2)) end
			end))
		end
		add(agent.ChildAdded:Connect(function(c) if S.on and not c:IsA("BasePart") then U.zev(A, "child", "+ " .. c.ClassName .. " " .. c.Name) end end))
		add(agent.AncestryChanged:Connect(function(_, p) if p == nil then U.died(A, "removed") end end))
	end
	-- (the last shot / gib / swing that could have hit this zombie)
	function U.lastHitter(agent)
		local h = S.lastHitOn[agent]
		if h and now() - h[3] < 1.5 then return h[1], h[2] end
		return nil
	end
	function U.died(A, how)
		if A.dead then return end
		A.dead = true
		local Z = A.Z
		Z.deaths = Z.deaths + 1
		local life = now() - A.born
		cap(Z.life, rd(life, 2), 800)
		local who, with = U.lastHitter(A.agent)
		U.inc(Z.killedBy, who or "?")
		if with then U.inc(Z.killedWith, with) end
		local R = S.curRound
		if R then R.deaths = R.deaths + 1 end
		U.zev(A, "died", how .. " after " .. fn(life, 1) .. "s in " .. tostring(A.state) .. (who and (" · " .. who) or "") .. (with and (" with " .. with) or ""), A.lastHit)
		A.diedT = T()
		for _, c in A.conns do pcall(function() c:Disconnect() end) end
		S.agents[A.agent] = nil
	end
	-- (a player was hurt: by the zombie whose action is pending on them - the nearest one acting)
	function U.playerHurt(pl, diff, hp)
		local ch = pl.Character
		local r = ch and ch:FindFirstChild("HumanoidRootPart")
		local best, bt
		for _, A in pairs(S.agents) do
			local p = A.pending
			if p and not p.landed and now() - p.at < 2.5 and (p.target == pl.Name or (r and A.root and (A.root.Position - r.Position).Magnitude < 14)) then
				if not bt or now() - p.at < bt then best, bt = A, now() - p.at end
			end
		end
		local R = S.curRound
		if R then R.damageTaken = R.damageTaken + diff end
		if best then
			local p = best.pending
			p.landed = true
			cap(p.act.windup, rd(bt, 3), 600)
			cap(p.act.dmg, rd(diff, 2), 600)
			U.inc(p.act.victims, pl.Name)
			local d = r and best.root and (best.root.Position - r.Position).Magnitude
			U.zev(best, "hit", p.state .. " hit " .. pl.Name .. " for " .. fn(diff, 1) .. " after " .. fn(bt, 3) .. "s at " .. fn(d or -1, 1) .. " studs", { hp = rd(hp, 1) })
			return best.kind .. " " .. p.state
		end
		local near, nd
		if r then
			for _, A in pairs(S.agents) do
				if A.root then
					local d = (A.root.Position - r.Position).Magnitude
					if not nd or d < nd then near, nd = A, d end
				end
			end
		end
		cap(S.otherDamage, { T(), pl.Name, rd(diff, 2), near and near.kind or nil, nd and rd(nd, 1) or nil, near and near.state or nil }, 3000)
		return nil
	end
	-- (the model drawn for a zombie: in the camera, "Orig" → its agent. Each kind's once, as a builder; its animations by state)
	function U.visual(m)
		if S.vSeen[m] then return end
		local o = m:FindFirstChild("Orig")
		if not (o and o:IsA("ObjectValue")) then return end
		S.vSeen[m] = true
		task.delay(0.3, function()
			local agent = o.Value
			local A = agent and S.agents[agent]
			if A then A.visual = m end
			local kind = A and A.kind or (agent and tostring(agent:GetAttribute("Type"))) or m.Name
			local Z = U.zType(kind)
			Z.visualN = (Z.visualN or 0) + 1
						if not Z.visual then task.delay(1.5, function() if m.Parent then X.job(function() Z.visual = U.snapOf(m, 3000) Z.visualName = m.Name end) end end) end
			pcall(U.variant, m, agent, Z)
			local function hookAn(an)
				conn(an.AnimationPlayed, function(tr)
					if not S.on then return end
					local id = aid(tr.Animation and tr.Animation.AnimationId)
					if not id then return end
					local st = A and A.state or "?"
					Z.anims[st] = Z.anims[st] or {}
					local key = id .. " " .. (U.animName(id) or (tr.Animation and tr.Animation.Name) or "")
					U.inc(Z.anims[st], key)
					if A and tr.Priority.Value >= Enum.AnimationPriority.Action.Value then U.zev(A, "anim", key .. " (" .. tr.Priority.Name .. ")") end
					if #(Z.animLens or {}) < 300 then Z.animLens = Z.animLens or {} Z.animLens[key] = rd(tr.Length, 3) end
				end)
			end
			for _, d in m:GetDescendants() do
				if d:IsA("Animator") then hookAn(d) end
				if d:IsA("Sound") then
					conn(d.Played, function() if S.on then U.inc(Z.sounds, d.Name .. " " .. tostring(aid(d.SoundId))) end end)
				end
			end
			conn(m.DescendantAdded, function(d)
				if d:IsA("Animator") then hookAn(d)
				elseif d:IsA("Sound") then conn(d.Played, function() if S.on then U.inc(Z.sounds, d.Name .. " " .. tostring(aid(d.SoundId))) end end) end
			end)
		end)
	end

	-------------------------------------------------------------------------------------------------- players
	function U.pl(pl)
		local R = S.pls[pl]
		if R then return R end
		R = { name = pl.Name, userId = pl.UserId, joined = T(), attrs = pl:GetAttributes(), ev = {}, anims = {}, animN = {}, tools = {}, shots = {}, gibs = {},
			pos = {}, deaths = 0, spawns = 0, hp = {}, sounds = {}, stats = {}, particles = {} }
		S.pls[pl] = R
		S.plOrder[#S.plOrder + 1] = R
		local function hookChar(ch) pcall(U.char, pl, R, ch) end
		if pl.Character then task.spawn(hookChar, pl.Character) end
		conn(pl.CharacterAdded, hookChar)
		conn(pl.AttributeChanged, function(k) if S.on then cap(R.ev, { T(), "player attr", k, lit(pl:GetAttribute(k)) }, 3000) end end)
		local ls = pl:FindFirstChild("leaderstats")
		local function watchStats(f)
			for _, v in f:GetDescendants() do
				if v:IsA("ValueBase") then
					R.stats[v.Name] = ser(v.Value)
					conn(v.Changed, function() if S.on then R.stats[v.Name] = ser(v.Value) cap(R.ev, { T(), "stat", v.Name, ser(v.Value) }, 3000) end end)
				end
			end
		end
		if ls then watchStats(ls) end
		conn(pl.ChildAdded, function(c) if c.Name == "leaderstats" then watchStats(c) end end)
		return R
	end
	function U.char(pl, R, ch)
		R.spawns = R.spawns + 1
		cap(R.ev, { T(), "spawned", ch.Name, ch:GetAttributes() and deep(ch:GetAttributes(), 6) or nil }, 3000)
		R.charAttrs = ch:GetAttributes()
		local tg = {}
		for _, t in ch:GetTags() do tg[#tg + 1] = t end
		R.tags = tg
		local h = ch:WaitForChild("Humanoid", 10)
		if not h then return end
		local hp = h.Health
		conn(h.HealthChanged, function(v)
			if not S.on then return end
			local d = hp - v
			hp = v
			if math.abs(d) > 0.01 then
				local src = d > 0 and U.playerHurt(pl, d, v) or nil
				cap(R.hp, { T(), rd(-d, 2), rd(v, 1), src }, 3000)
			end
			if v <= 0 and not R.dead then
				R.dead = true
				R.deaths = R.deaths + 1
				local cr = S.curRound
				if cr then cr.playerDeaths = cr.playerDeaths + 1 end
				cap(R.ev, { T(), "died", "round " .. tostring(S.roundN and S.roundN.Value or "?") }, 3000)
			end
		end)
		R.dead = false
		conn(h.StateChanged, function(_, new)
			if S.on and (new == Enum.HumanoidStateType.Ragdoll or new == Enum.HumanoidStateType.FallingDown or new == Enum.HumanoidStateType.Physics or new == Enum.HumanoidStateType.Seated) then
				cap(R.ev, { T(), "humanoid", new.Name }, 3000)
			end
		end)
		local function hookAn(an)
			conn(an.AnimationPlayed, function(tr)
				if not S.on then return end
				local id = aid(tr.Animation and tr.Animation.AnimationId)
				if not id then return end
				local nm = U.animName(id)
				U.inc(R.animN, id .. " " .. (nm or (tr.Animation and tr.Animation.Name) or ""))
				if tr.Priority.Value >= Enum.AnimationPriority.Action.Value or nm then
					local tool = ch:FindFirstChildOfClass("Tool")
					cap(R.anims, { T(), id, nm, rd(tr.Speed, 2), tool and tool.Name or nil }, 4000)
				end
			end)
		end
		local an = h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 5)
		if an then hookAn(an) end
		-- (what they hold / draw / holster)
		local function toolIn(t)
			if not t:IsA("Tool") then return end
			pcall(U.learnAnims, t, t.Name)
			cap(R.tools, { T(), "equip", t.Name }, 3000)
			pcall(U.catalogTool, t, pl)
			if pl ~= LP then pcall(U.oppTool, pl, t) end
		end
		-- (3.38) the remotes the server keeps on characters (GrabRemote...), the humanoid's own attributes
		pcall(U.charRemotes, ch, R)
		conn(h.AttributeChanged, function(k) if S.on then cap(R.ev, { T(), "humanoid attr", k, lit(h:GetAttribute(k)) }, 3000) end end)
		for _, t in ch:GetChildren() do toolIn(t) end
		conn(ch.ChildAdded, function(t)
			if S.on then
				toolIn(t)
				if pl == LP and t:IsA("Tool") then
					task.delay(0.5, function() pcall(U.casSnap, "equipped " .. t.Name) end)
					task.delay(0.8, function() if S.on then pcall(U.hudSnap, "equipped " .. t.Name) end end)
					task.delay(2.5, function() if S.on then pcall(U.hudSnap, "held " .. t.Name) end end)
				end
			end
		end)
		conn(ch.ChildRemoved, function(t)
			if S.on and t:IsA("Tool") then
				cap(R.tools, { T(), "unequip", t.Name }, 3000)
				if pl == LP then task.delay(0.6, function() if S.on then pcall(U.hudSnap, "unequipped " .. t.Name) end end) end
			end
		end)
		if pl == LP then task.delay(2, function() if S.on and ch.Parent then pcall(U.meSnap, ch) pcall(U.hudSnap, "spawned") end end) end
		local torso = ch:WaitForChild("Torso", 5) or ch:FindFirstChild("UpperTorso")
		if torso then
			local function joint(j)
				if not j:IsA("JointInstance") then return end
				if string.find(j.Name, "HandleWeld") or string.find(j.Name, "Holster") then
					conn(j:GetPropertyChangedSignal("Enabled"), function()
						if S.on then cap(R.tools, { T(), j.Enabled and "on: " .. j.Name or "off: " .. j.Name }, 3000) end
					end)
				end
			end
			for _, j in torso:GetChildren() do joint(j) end
			conn(torso.ChildAdded, joint)
		end
		local function snd(s)
			if s:IsA("Sound") then
				conn(s.Played, function() if S.on then U.inc(R.sounds, s.Name .. " " .. tostring(aid(s.SoundId))) end end)
			end
		end
		for _, s in ch:GetDescendants() do snd(s) end
		conn(ch.DescendantAdded, snd)
		conn(ch.AttributeChanged, function(k)
			if not S.on then return end
			local now2 = now()
			R.attrLast = R.attrLast or {}
			if now2 - (R.attrLast[k] or 0) < 0.5 then return end
			R.attrLast[k] = now2
			cap(R.ev, { T(), "char attr", k, lit(ch:GetAttribute(k)) }, 3000)
		end)
		local us = ch:FindFirstChild("UserStates") or ch:WaitForChild("UserStates", 3)
		if us then
			local function usv(v)
				if v:IsA("ValueBase") then
					conn(v.Changed, function() if S.on then cap(R.ev, { T(), "state", v.Name, ser(v.Value) }, 3000) if pl == LP then pcall(U.after, "state " .. v.Name .. "=" .. ser(v.Value)) end end end)
				end
				conn(v.AttributeChanged, function(k) if S.on then cap(R.ev, { T(), "state@", v.Name .. "@" .. k, lit(v:GetAttribute(k)) }, 3000) end end)
			end
			for _, v in us:GetDescendants() do usv(v) end
			conn(us.DescendantAdded, function(v) if S.on then cap(R.ev, { T(), "state +", v.ClassName .. " " .. v.Name }, 3000) usv(v) end end)
			conn(us.DescendantRemoving, function(v) if S.on then cap(R.ev, { T(), "state -", v.ClassName .. " " .. v.Name }, 3000) end end)
		end
	end
	-- (a shot from the server's tracer: the player nearest where it started)
	function U.shot(isYou, from, to, opts)
		if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" then return end
		local pl
		if isYou == true then pl = LP else
			local bd
			for _, p2 in P:GetPlayers() do
				local ch = p2.Character
				local hd = ch and ch:FindFirstChild("Head")
				if hd then
					local d = (hd.Position - from).Magnitude
					if d < 12 and (not bd or d < bd) then pl, bd = p2, d end
				end
			end
		end
		local miss = type(opts) == "table" and opts.Miss
		local len = (to - from).Magnitude
		local tool = pl and pl.Character and pl.Character:FindFirstChildOfClass("Tool")
		local e = { T(), rd(len, 1), not miss, tool and tool.Name or nil, type(opts) == "table" and ser(opts) or nil }
		if pl then cap(U.pl(pl).shots, e, 3000) else cap(S.strayShots, e, 2000) end
		-- (which zombie it ended at)
		local bestA, bd
		for agent, A in pairs(S.agents) do
			if A.root then
				local d = (A.root.Position - to).Magnitude
				if d < 4 and (not bd or d < bd) then bestA, bd = agent, d end
			end
		end
		if bestA then S.lastHitOn[bestA] = { pl and pl.Name or "?", tool and tool.Name or "shot", now() } end
		if isYou == true then
			local cam = workspace.CurrentCamera
			local dir = (to - from).Unit
			local spread = cam and math.deg(math.acos(math.clamp(dir:Dot(cam.CFrame.LookVector), -1, 1))) or nil
			cap(S.myShots, { T(), U.v3(from), U.v3(to), rd(len, 1), not miss, spread and rd(spread, 3) or nil, tool and tool.Name or nil,
				S.lastFire and rd(now() - S.lastFire, 3) or nil }, 3000)
		end
	end

	-------------------------------------------------------------------------------------------------- your weapons
	function U.catalogTool(t, owner)
		local key = t.Name
		if S.tools[key] then
			if owner == LP and not S.tools[key].mine then S.tools[key].mine = true U.watchMyTool(t) end
			return
		end
		local W = { name = key, at = T(), owner = owner and owner.Name, mine = owner == LP, attrs = t:GetAttributes(), tags = t:GetTags(), anims = {}, children = {} }
		S.tools[key] = W
		S.toolOrder[#S.toolOrder + 1] = key
		local cfg = t:FindFirstChild("Configuration")
		if cfg then W.config = cfg:GetAttributes() end
		for _, c in t:GetChildren() do
			local ok, v = pcall(function() return c.Value end)
			W.children[#W.children + 1] = c.ClassName .. " " .. c.Name .. (ok and (" = " .. (typeof(v) == "Instance" and sp(v, 4) or tostring(v))) or "")
		end
		local af = t:FindFirstChild("Animations")
		if af then
			for _, a in af:GetDescendants() do
				if a:IsA("Animation") then W.anims[#W.anims + 1] = sp(a, 3) .. " " .. tostring(a.AnimationId) end
			end
		end
		local mr = t:FindFirstChild("ModelReference")
		local model = (mr and mr.Value) or t:FindFirstChild("Model")
		local hw = t:FindFirstChild("HandleWeldRef")
		local j = hw and hw.Value
		if j and j:IsA("JointInstance") then
			W.grip = { name = j.Name, part0 = j.Part0 and j.Part0.Name, part1 = j.Part1 and j.Part1.Name, C0 = lit(j.C0), C1 = lit(j.C1) }
		end
		X.job(function()
			W.tree = U.snapOf(t, 3000)
			if model and model.Parent ~= t then W.model = U.snapOf(model, 3000) end
		end)
		if W.mine then U.watchMyTool(t) end
	end
	function U.watchMyTool(t)
		if S.myToolSeen[t] then return end
		S.myToolSeen[t] = true
		local W = S.tools[t.Name]
		W.traffic = W.traffic or {}
		W.ammo = W.ammo or {}
		for _, d in t:GetDescendants() do
			if d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" then
				conn(d.OnClientEvent, function(...)
					if not S.on then return end
					local a = table.pack(...)
					cap(W.traffic, { T(), "⇠ " .. d.Name, U.args(a, a.n) }, 4000)
				end)
				if X.pwHooks then GAME.outRemotes[d] = true end
			end
			if d:IsA("ValueBase") and (d.Name == "ShotsLoaded" or d.Name == "ReloadStage") then
				conn(d.Changed, function() if S.on then cap(W.ammo, { T(), d.Name, ser(d.Value) }, 3000) pcall(U.after, d.Name .. "=" .. ser(d.Value)) end end)
				conn(d.AttributeChanged, function(k) if S.on then cap(W.ammo, { T(), d.Name .. "@" .. k, ser(d:GetAttribute(k)) }, 3000) end end)
			end
		end
		conn(t.AttributeChanged, function(k) if S.on then cap(W.ammo, { T(), "tool@" .. k, ser(t:GetAttribute(k)) }, 3000) end end)
		local cfg = t:FindFirstChild("Configuration")
		if cfg then conn(cfg.AttributeChanged, function(k) if S.on then cap(W.ammo, { T(), "config@" .. k, ser(cfg:GetAttribute(k)) }, 3000) end end) end
	end
	-- (your animations, with markers)
	function U.myAnimator(an)
		if S.anSeen[an] then return end
		S.anSeen[an] = true
		conn(an.AnimationPlayed, function(tr)
			if not S.on then return end
			local id = aid(tr.Animation and tr.Animation.AnimationId)
			local ch = me()
			local tool = ch and ch:FindFirstChildOfClass("Tool")
			local e = { t = T(), id = id, name = U.animName(id), speed = rd(tr.Speed, 3), length = rd(tr.Length, 3), looped = tr.Looped, prio = tr.Priority.Name,
				tool = tool and tool.Name, marks = {} }
			if e.length <= 0 then task.delay(0.5, function() pcall(function() if e.length <= 0 then e.length = rd(tr.Length, 3) end end) end) end
			if not e.name and tr.Priority.Value < Enum.AnimationPriority.Action.Value and not tool then return end
			if not cap(S.myAnims, e, 5000) then return end
			local cs = {}
			for _, mk in S.MARKERS do
				local ok, sg = pcall(tr.GetMarkerReachedSignal, tr, mk)
				if ok and sg then
					cs[#cs + 1] = sg:Connect(function(param) if #e.marks < 40 then e.marks[#e.marks + 1] = { mk, rd(tr.TimePosition, 3), param ~= nil and tostring(param) or nil } end end)
				end
			end
			cs[#cs + 1] = tr.KeyframeReached:Connect(function(k) if #e.marks < 40 and k ~= "Keyframe" then e.marks[#e.marks + 1] = { "kf:" .. k, rd(tr.TimePosition, 3) } end end)
			local st
			st = tr.Stopped:Connect(function()
				e.stopped = rd(T() - e.t, 3)
				for _, c in cs do c:Disconnect() end
				st:Disconnect()
			end)
		end)
	end

	-------------------------------------------------------------------------------------------------- hooks (HK): what you send
	function S.hk(kind, inst, a, b2, t)
		if not S.on then return end
		pcall(U.hkExt, kind, inst, a, b2, t)
		if kind == "Out" or kind == "Ret" or kind == "Sent" then
			local nm = typeof(inst) == "Instance" and sp(inst, 3) or "?"
			local tool = typeof(inst) == "Instance" and inst:FindFirstAncestorOfClass("Tool")
			local txt = U.args(a or {}, a and a.n, 800)
			local tt = t and rd(t - S.t0, 3) or T()
			cap(S.events, { tt, kind == "Ret" and "↩ answer" or "⇢ you", nm, txt }, 30000)
			if tool and kind ~= "Ret" then
				local W = S.tools[tool.Name]
				if W then
					W.traffic = W.traffic or {}
					cap(W.traffic, { tt, "⇢ " .. inst.Name, txt }, 4000)
				end
				if a and a[1] == "Fire" then S.lastFire = now() end
				-- (your melee hit on a zombie: who to credit)
				if a and type(a[1]) == "string" and (string.find(a[1], "HitZombie") or a[1] == "ThrustCharge" or a[1] == "FeedbackStun" or string.find(a[1], "Bayonet_Hit")) and typeof(a[2]) == "Instance" then
					S.lastHitOn[a[2]] = { LP.Name, tool.Name .. " " .. a[1], now() }
				end
			end
		end
	end

	-------------------------------------------------------------------------------------------------- the world (once)
	function U.world()
		local Wd = {}
		S.world = Wd
		Wd.gameStates = {}
		local gs = REP:FindFirstChild("GameStates")
		if gs then
			for _, v in gs:GetDescendants() do
				X.check()
				local ok, val = pcall(function() return v.Value end)
				Wd.gameStates[#Wd.gameStates + 1] = sp(v, 4) .. " (" .. v.ClassName .. ")" .. (ok and (" = " .. (typeof(val) == "Instance" and sp(val, 4) or ser(val))) or "")
			end
		end
		Wd.wsAttrs = workspace:GetAttributes()
		Wd.lighting = {}
		for _, k in { "Ambient", "Brightness", "ClockTime", "ColorShift_Bottom", "ColorShift_Top", "EnvironmentDiffuseScale", "EnvironmentSpecularScale",
			"ExposureCompensation", "FogColor", "FogEnd", "FogStart", "GeographicLatitude", "GlobalShadows", "OutdoorAmbient", "ShadowSoftness", "Technology" } do
			Wd.lighting[k] = lit(gp(LIGHT, k))
		end
		Wd.lightKids = {}
		for _, o in LIGHT:GetChildren() do Wd.lightKids[#Wd.lightKids + 1] = { o.Name, o.ClassName, U.snapOf(o, 60) } end
		-- (every Configuration in ReplicatedStorage: every weapon's / item's stats)
		Wd.configs = {}
		for _, d in REP:GetDescendants() do
			if d:IsA("Configuration") and #Wd.configs < 600 then
				X.check()
				local at = d:GetAttributes()
				local kids = {}
				for _, c in d:GetChildren() do
					local ok, v = pcall(function() return c.Value end)
					if ok then kids[c.Name] = typeof(v) == "Instance" and sp(v, 4) or v end
				end
				if next(at) or next(kids) then Wd.configs[#Wd.configs + 1] = { path = sp(d, 6), attrs = at, values = kids, parentAttrs = d.Parent and d.Parent:GetAttributes() } end
			end
		end
		-- (its data modules, in full; each zombie kind's module; MapModeInfo)
		Wd.modules = {}
		local function want(m)
			local fp = m:GetFullName()
			return string.find(fp, "Modules%.Data") or string.find(fp, "MapModeInfo") or string.find(fp, "ZombieReplications") or string.find(fp, "Humans")
				or string.find(fp, "Modules%.Gameplay%.[%w]*Data") or string.find(fp, "Config") or string.find(fp, "Settings") or string.find(fp, "Stats")
				or string.find(fp, "Bindings") or string.find(fp, "Keybinds") or string.find(fp, "ClassData") or string.find(fp, "ShopInfo")
		end
		local mods = {}
		for _, root in { REP, game:GetService("ReplicatedFirst") } do
			for _, m in root:GetDescendants() do
				if m:IsA("ModuleScript") and want(m) and #mods < 160 then mods[#mods + 1] = m end
			end
		end
		for _, m in mods do
			X.check()
			local ok, v = pcall(require, m)
			Wd.modules[#Wd.modules + 1] = { path = sp(m, 7), ok = ok, value = ok and v or tostring(v) }
		end
		-- (each zombie kind's animation and sound lists, in ZombieReplication)
		pcall(U.zombieTemplates, Wd)
		Wd.zombieAssets = {}
		local zr = game:GetService("ReplicatedFirst"):FindFirstChild("ZombieReplication")
		if zr then
			for _, d in zr:GetDescendants() do
				if (d:IsA("Animation") or d:IsA("Sound")) and #Wd.zombieAssets < 3000 then
					Wd.zombieAssets[#Wd.zombieAssets + 1] = sp(d, 5) .. " " .. tostring(d:IsA("Animation") and d.AnimationId or d.SoundId)
				end
			end
			pcall(U.learnAnims, zr, "Zombie")
		end
		-- (your player folders: Options, Stats, ...)
		Wd.folders = {}
		for _, f in LP:GetChildren() do
			if f:IsA("Folder") or f:IsA("Configuration") then
				local o = {}
				for _, v in f:GetDescendants() do
					if v:IsA("ValueBase") and #o < 600 then
						local ok, val = pcall(function() return v.Value end)
						o[#o + 1] = sp(v, 3) .. " = " .. (ok and ser(val) or "?")
					end
				end
				Wd.folders[f.Name] = o
			end
		end
		Wd.playerAttrs = LP:GetAttributes()
		-- (the map: its top level, every spawn / objective point)
		Wd.map = {}
		for _, c in workspace:GetChildren() do
			if not c:IsA("Terrain") and not c:IsA("Camera") then
				Wd.map[#Wd.map + 1] = c.ClassName .. " " .. c.Name .. " (" .. #c:GetChildren() .. ")"
			end
		end
		Wd.points = {}
		for _, d in workspace:GetDescendants() do
			if #Wd.points >= 400 then break end
			if d:IsA("BasePart") or d:IsA("Attachment") then
				local n = string.lower(d.Name)
				if string.find(n, "spawn") or string.find(n, "objective") or string.find(n, "capture") or string.find(n, "point") or d:IsA("SpawnLocation") then
					local pos = posOf(d)
					Wd.points[#Wd.points + 1] = sp(d, 4) .. " " .. d.ClassName .. " " .. (pos and U.v3(pos) or "")
				end
			end
		end
		-- (every remote, by name)
		Wd.remotes = {}
		for _, d in REP:GetDescendants() do
			if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent") and #Wd.remotes < 800 then
				Wd.remotes[#Wd.remotes + 1] = sp(d, 4) .. " " .. d.ClassName
			end
		end
		-- (every tool the game keeps in ReplicatedStorage: its animations named)
		for _, d in REP:GetDescendants() do
			if d:IsA("Tool") then pcall(U.learnAnims, d, d.Name) end
		end
		S.worldDone = T()
	end

	-------------------------------------------------------------------------------------------------- start / stop
	function S.start()
		if S.on then return end
		S.on = true
		S.t0 = now()
		S.when = os.date("%Y-%m-%d %H:%M:%S")
		S.conns = {}
		S.rounds, S.roundList, S.curRound, S.alive = {}, {}, nil, {}
		S.ztypes, S.zorder, S.agents, S.zlog, S.zSeen, S.zAlive = {}, {}, {}, {}, 0, 0
		S.vSeen, S.anSeen, S.myToolSeen = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
		S.lastHitOn = setmetatable({}, { __mode = "k" })
		S.pls, S.plOrder, S.strayShots, S.myShots, S.otherDamage = {}, {}, {}, {}, {}
		S.tools, S.toolOrder, S.myAnims, S.motion, S.events, S.saves = {}, {}, {}, {}, {}, {}
		S.animNames = {}
		pcall(U.extInit)
		HK.on = true
		HK.q2 = true
		HK.rets = true
		-- (the world first: its animation names are used by everything after)
		X.job(function() pcall(U.world) end)
		-- (rounds)
		local gs = REP:FindFirstChild("GameStates")
		if gs then
			U.watchValues(gs, "")
			local gp2 = gs:FindFirstChild("Gameplay")
			S.roundN = gp2 and gp2:FindFirstChild("RoundNumber")
			if S.roundN then U.newRound(S.roundN.Value) end
		end
		conn(workspace.AttributeChanged, function(k) if S.on then U.round("workspace@" .. k, ser(workspace:GetAttribute(k))) end end)
		local gl = workspace:FindFirstChild("Global")
		if gl then
			for _, s in gl:GetDescendants() do
				if s:IsA("Sound") then conn(s.Played, function() if S.on then U.round("sound", s.Name, tostring(aid(s.SoundId))) end end) end
			end
		end
		-- (zombies: the server's agents)
		local zf = workspace:FindFirstChild("Zombies")
		local function agent(m) if m:IsA("Model") then task.defer(function() pcall(U.track, m) end) end end
		if zf then
			for _, m in zf:GetChildren() do agent(m) end
			conn(zf.ChildAdded, function(m) if S.on then agent(m) end end)
		end
		local CSV = game:GetService("CollectionService")
		conn(CSV:GetInstanceRemovedSignal("Zombies"), function(m)
			local A = S.agents[m]
			if A and S.on then U.died(A, "killed") end
		end)
		conn(CSV:GetInstanceAddedSignal("Zombies"), function(m) if S.on then agent(m) end end)
		-- (their drawn models, in the camera)
		local function camHook(c)
			if not c or S.camSeen == c then return end
			S.camSeen = c
			for _, m in c:GetChildren() do if m:IsA("Model") then pcall(U.visual, m) end end
			conn(c.ChildAdded, function(m) if S.on and m:IsA("Model") then task.delay(0.1, function() pcall(U.visual, m) end) end end)
		end
		camHook(workspace.CurrentCamera)
		conn(workspace:GetPropertyChangedSignal("CurrentCamera"), function() camHook(workspace.CurrentCamera) end)
		-- (3.38: the deep recorders)
		local okX, eX = pcall(U.extStart)
		if not okX then warn("[MoveLogger] Powder deep recorders:", eX) end
		-- (players)
		for _, pl in P:GetPlayers() do pcall(U.pl, pl) end
		conn(P.PlayerAdded, function(pl) if S.on then pcall(U.pl, pl) end end)
		conn(P.PlayerRemoving, function(pl) local R = S.pls[pl] if R then cap(R.ev, { T(), "left" }, 3000) end end)
		-- (you: your animator, your tools)
		local function hookMe(ch)
			if not ch then return end
			local h = ch:WaitForChild("Humanoid", 10)
			local an = h and (h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 5))
			if an then U.myAnimator(an) end
		end
		task.spawn(hookMe, me())
		conn(LP.CharacterAdded, hookMe)
		task.spawn(function()
			local bp = LP:WaitForChild("Backpack", 20)
			if not bp then return end
			for _, t in bp:GetChildren() do if t:IsA("Tool") then pcall(U.catalogTool, t, LP) end end
			conn(bp.ChildAdded, function(t) if S.on and t:IsA("Tool") then task.delay(0.3, function() pcall(U.catalogTool, t, LP) end) end end)
		end)
		conn(LP.ChildAdded, function(c)
			if c:IsA("Backpack") then
				conn(c.ChildAdded, function(t) if S.on and t:IsA("Tool") then task.delay(0.3, function() pcall(U.catalogTool, t, LP) end) end end)
			end
		end)
		-- (everything the server sends: every remote in ReplicatedStorage, by name)
		for _, d in REP:GetDescendants() do
			if d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" then
				local nm = sp(d, 3)
				conn(d.OnClientEvent, function(...)
					if not S.on then return end
					local a = table.pack(...)
					cap(S.events, { T(), "⇠", nm, U.args(a, a.n, 800) }, 30000)
					if d.Name == "Tracers" then pcall(U.shot, a[1], a[2], a[3], a[4])
					elseif d.Name == "Gib" then
						local who = typeof(a[1]) == "Instance" and a[1]:IsA("Player") and a[1] or nil
						if who then cap(U.pl(who).gibs, { T(), typeof(a[3]) == "Instance" and a[3].Name or ser(a[3]) }, 2000) end
						if typeof(a[2]) == "Instance" then S.lastHitOn[a[2]] = { who and who.Name or "?", "gib", now() } end
					elseif d.Name == "EmitParticles" then
						local first = type(a[2]) == "table" and a[2][1]
						local ch = typeof(first) == "Instance" and U.charOf(first)
						local pl = ch and P:GetPlayerFromCharacter(ch)
						if pl then U.inc(U.pl(pl).particles, tostring(a[1]) .. " " .. (typeof(first) == "Instance" and sp(first, 3) or "")) end
					end
				end)
			end
		end
		-- (1 a second: alive counts, everyone's place; 20 a second while you hold a weapon: camera / weapon / FOV)
		local acc, acc2 = 0, 0
		local lastCam, lastW, lastFov
		conn(RS.RenderStepped, function(dt)
			if not S.on then return end
			acc, acc2 = acc + dt, acc2 + dt
			if acc >= 1 then
				acc = 0
				local nz = 0
				for _, A in pairs(S.agents) do if not A.dead then nz = nz + 1 end end
				S.zAlive = nz
				local np = 0
				for _, pl in P:GetPlayers() do
					local ch = pl.Character
					local h = ch and ch:FindFirstChildOfClass("Humanoid")
					local r = ch and ch:FindFirstChild("HumanoidRootPart")
					if h and h.Health > 0 then np = np + 1 end
					if r then
						local R = U.pl(pl)
						local tool = ch:FindFirstChildOfClass("Tool")
						cap(R.pos, { T(), rd(r.Position.X, 1), rd(r.Position.Y, 1), rd(r.Position.Z, 1), rd((r.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude, 1),
							h and rd(h.Health, 0) or nil, tool and tool.Name or nil }, 4000)
					end
				end
				cap(S.alive, { T(), nz, np }, 20000)
				local R = S.curRound
				if R and nz > R.maxAlive then R.maxAlive = nz end
				-- (each zombie's speed by state, 1 a second)
				for _, A in pairs(S.agents) do
					if A.root and not A.dead then
						local v = (A.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
						local Z = A.Z
						Z.speed[A.state] = Z.speed[A.state] or {}
						cap(Z.speed[A.state], rd(v, 2), 800)
					end
				end
			end
			if acc2 < 0.05 then return end
			acc2 = 0
			local ch = me()
			local tool = ch and ch:FindFirstChildOfClass("Tool")
			local c = workspace.CurrentCamera
			if not (tool and c) then return end
			local head = ch:FindFirstChild("Head")
			if head then
				local r = head.CFrame:ToObjectSpace(c.CFrame)
				if not lastCam or (r.Position - lastCam.Position).Magnitude > 0.02 or r.LookVector:Dot(lastCam.LookVector) < 0.9999 then
					lastCam = r
					local rx, ry, rz = r:ToOrientation()
					cap(S.motion, { T(), "cam", rd(r.X, 3), rd(r.Y, 3), rd(r.Z, 3), rd(math.deg(rx), 2), rd(math.deg(ry), 2), rd(math.deg(rz), 2), tool.Name }, 15000)
				end
			end
			local mr = tool:FindFirstChild("ModelReference")
			local model = mr and mr.Value
			local hd = model and model:FindFirstChild("Handle")
			if hd then
				local r = c.CFrame:ToObjectSpace(hd.CFrame)
				if not lastW or (r.Position - lastW.Position).Magnitude > 0.01 or r.LookVector:Dot(lastW.LookVector) < 0.9999 then
					lastW = r
					local rx, ry, rz = r:ToOrientation()
					cap(S.motion, { T(), "weapon", rd(r.X, 3), rd(r.Y, 3), rd(r.Z, 3), rd(math.deg(rx), 2), rd(math.deg(ry), 2), rd(math.deg(rz), 2), tool.Name }, 15000)
				end
			end
			if c.FieldOfView ~= lastFov then
				lastFov = c.FieldOfView
				cap(S.motion, { T(), "fov", rd(lastFov, 2) }, 15000)
			end
		end)
		-- (the UI recorder for all of it, and the whole HUD now)
		S.hud = {}
		if X.uiStart and not X.ui.on then pcall(X.uiStart, "powder") S.ownUI = true end
		X.job(function()
			for _, g2 in PG:GetChildren() do
				if g2:IsA("LayerCollector") and not X.uiMine(g2) then
					X.check()
					cap(S.hud, { name = g2.Name, class = g2.ClassName, enabled = gp(g2, "Enabled"), tree = U.snapOf(g2, C.UITreeNodes) }, 80)
				end
			end
		end)
		task.spawn(function()
			while S.on do
				task.wait(60)
				if S.on then pcall(S.save, false) end
			end
		end)
		if toast then toast("Powder session: on - just play (saves every 60s)") end
	end
	function S.stop()
		if not S.on then return end
		S.on = false
		for _, c in S.conns do pcall(function() c:Disconnect() end) end
		for _, A in pairs(S.agents) do for _, c in A.conns do pcall(function() c:Disconnect() end) end end
		if S.curRound then S.curRound.to = T() end
		if S.ownUI and X.uiStop then
			local ok, r = pcall(X.uiStop, "Powder session UI")
			if ok then S.uiRec = r end
			S.ownUI = false
		end
		HK.on = Rec.state ~= "idle" or (X.ui and X.ui.on) or false
		HK.q2 = (X.PR and X.PR.on) or false
		HK.rets = false
		task.spawn(function()
			local w = 0
			while S.saving and w < 600 do task.wait(0.1) w = w + 1 end
			pcall(S.save, true)
		end)
	end

	-------------------------------------------------------------------------------------------------- write-ups
	local function treeText(a, tree, ind)
		if not tree then a(ind .. "nil") return end
		a(ind .. "function() return " .. string.gsub(X.treeLua(tree, ind), "^%s+", "") .. " end")
	end
	local function head(a, what)
		a("-- MoveLogger 3.47 · Powder session · " .. what .. " · " .. tostring(S.when) .. " · " .. fn(now() - (S.t0 or now()), 0) .. "s · place " .. tostring(game.PlaceId))
		a("-- (At / first numbers = seconds from the session start)")
	end
	local function cnt(t)
		local o = {}
		for k, n in pairs(t or {}) do o[#o + 1] = { k, n } end
		table.sort(o, function(x, y) return x[2] > y[2] end)
		local s = {}
		for i, p in o do if i > 80 then break end s[#s + 1] = "[" .. qs(p[1]) .. "] = " .. p[2] end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	local function rows(list, f)
		local o = {}
		for _, e in list do
			local x = {}
			for i = 1, #e do
				local v = e[i]
				x[i] = type(v) == "string" and qs(v) or (type(v) == "number" and fn(v, 3)) or (type(v) == "table" and deep(v, 6)) or tostring(v)
			end
			o[#o + 1] = "{ " .. table.concat(x, ", ") .. " }"
		end
		return o
	end

	-------------------------------------------------------------------------------------------------- (3.38) deep recorders
	-- What 3.37 didn't see: how the first person view is made (Powder's FirstPersonController: your own arms and weapon
	-- driven from the camera - shoulder / HandleWeld C0s, the torso's LocalTransparencyModifier, ADS FOV), what each of
	-- your presses did (aim first, fire on the next press...), every particle / effect / tween / sound in the world, the
	-- sappers' buildings (blueprints, placing, health, what broke them), grabs / pins / struggles (the GrabRemote on your
	-- character, both sides' animations, where the zombie holds you, how it ends), other players' weapons (their pose
	-- while armed, their ammo, their third-person sounds), and the game's own raycasts / animation calls / PivotTo.
	S.X = {}
	local E = S.X
	function U.extInit()
		E.view, E.viewLast, E.viewSum = {}, {}, {}
		E.inputs, E.lastInput, E.flows = {}, nil, {}
		E.cas = {}
		E.fx, E.fxOrder, E.fxRoots, E.fxRootOrder, E.fxSeen = {}, {}, {}, {}, setmetatable({}, { __mode = "k" })
		E.tweens, E.tweenN, E.light, E.sounds, E.soundOrder, E.sndSeen = {}, {}, {}, {}, {}, setmetatable({}, { __mode = "k" })
		E.blueprints, E.builds, E.buildOrder, E.buildTypes, E.bSeen = {}, {}, {}, {}, setmetatable({}, { __mode = "k" })
		E.grabs, E.grab, E.zgrabs, E.charRemotes, E.crSeen = {}, nil, {}, {}, setmetatable({}, { __mode = "k" })
		E.pose, E.oppAmmo, E.oppTraffic, E.oppSounds, E.otSeen = {}, {}, {}, {}, setmetatable({}, { __mode = "k" })
		E.calls, E.queries, E.qScripts, E.pivots = {}, {}, {}, {}
		E.camKids, E.ckSeen = {}, setmetatable({}, { __mode = "k" })
		E.player = {}
	end
	function U.yaw(cf) local lv = cf.LookVector return math.deg(math.atan2(-lv.X, -lv.Z)) end
	function U.cfs(cf)
		if typeof(cf) ~= "CFrame" then return "nil" end
		local rx, ry, rz = cf:ToOrientation()
		return string.format("{%s,%s,%s | %s,%s,%s}", fn(cf.X, 3), fn(cf.Y, 3), fn(cf.Z, 3), fn(math.deg(rx), 1), fn(math.deg(ry), 1), fn(math.deg(rz), 1))
	end
	function U.cfDiff(a, b)
		if typeof(a) ~= "CFrame" or typeof(b) ~= "CFrame" then return a ~= b end
		return (a.Position - b.Position).Magnitude > 0.01 or a.LookVector:Dot(b.LookVector) < 0.9998 or a.UpVector:Dot(b.UpVector) < 0.9998
	end
	-- (the names of the Action-or-higher animations playing on an animator now)
	function U.playing(an, minPrio)
		local o = {}
		if not an then return o end
		local ok, list = pcall(an.GetPlayingAnimationTracks, an)
		if not ok then return o end
		for _, tr in list do
			if #o >= 6 then break end
			if tr.Priority.Value >= (minPrio or Enum.AnimationPriority.Action.Value) then
				local id = aid(tr.Animation and tr.Animation.AnimationId)
				o[#o + 1] = (U.animName(id) or (tr.Animation and tr.Animation.Name) or tostring(id)) .. "@" .. fn(tr.TimePosition, 2)
			end
		end
		return o
	end
	function U.myAn()
		local ch = me()
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		return h and h:FindFirstChildOfClass("Animator")
	end
	function U.handleMotor(ch)
		if not ch then return nil end
		local torso = ch:FindFirstChild("Torso")
		if torso then
			for _, j in torso:GetChildren() do
				if j:IsA("Motor6D") and string.find(j.Name, "^HandleWeld") and j.Enabled then return j end
			end
		end
		local arm = ch:FindFirstChild("Right Arm")
		if arm then
			for _, j in arm:GetChildren() do
				if j:IsA("Motor6D") and string.find(j.Name, "HandleWeld") then return j end
			end
		end
		return nil
	end

	-------------------------------------------------------------------------------------------------- first person / camera
	function U.viewTick()
		local ch = me()
		local c = workspace.CurrentCamera
		if not (ch and c) then return end
		local head = ch:FindFirstChild("Head")
		local torso = ch:FindFirstChild("Torso")
		local root = ch:FindFirstChild("HumanoidRootPart")
		local h = ch:FindFirstChildOfClass("Humanoid")
		local tool = ch:FindFirstChildOfClass("Tool")
		local L = E.viewLast
		local fp = torso and torso.LocalTransparencyModifier >= 0.98 or false
		local zoom = (c.Focus.Position - c.CFrame.Position).Magnitude
		local rel = head and head.CFrame:ToObjectSpace(c.CFrame) or nil
		local trel = torso and torso.CFrame:ToObjectSpace(c.CFrame) or nil
		local rs = torso and torso:FindFirstChild("Right Shoulder")
		local ls = torso and torso:FindFirstChild("Left Shoulder")
		local hm = U.handleMotor(ch)
		local row = {
			t = T(), tool = tool and tool.Name or nil, fp = fp, fov = rd(c.FieldOfView, 2), zoom = rd(zoom, 2), camType = c.CameraType.Name,
			mouse = UIS.MouseBehavior.Name, icon = UIS.MouseIconEnabled, sens = rd(UIS.MouseDeltaSensitivity, 3),
			autoRotate = h and h.AutoRotate, camOffset = h and U.v3(h.CameraOffset) or nil,
			yawDiff = (root and rd(((U.yaw(c.CFrame) - U.yaw(root.CFrame) + 540) % 360) - 180, 1)) or nil,
			pitch = rd(math.deg(math.asin(math.clamp(c.CFrame.LookVector.Y, -1, 1))), 1),
		}
		-- (only what changed since the last row)
		local changed = false
		local out = { T() }
		local function put(k, v, same)
			if not same then changed = true out[#out + 1] = k .. "=" .. tostring(v) end
		end
		put("tool", row.tool or "-", L.tool == row.tool)
		put("firstPerson", row.fp, L.fp == row.fp)
		put("fov", row.fov, L.fov == row.fov)
		put("zoom", row.zoom, L.zoom and math.abs(L.zoom - row.zoom) < 0.05)
		put("camType", row.camType, L.camType == row.camType)
		put("mouse", row.mouse, L.mouse == row.mouse)
		put("mouseIcon", row.icon, L.icon == row.icon)
		put("sensitivity", row.sens, L.sens == row.sens)
		put("autoRotate", row.autoRotate, L.autoRotate == row.autoRotate)
		put("cameraOffset", row.camOffset, L.camOffset == row.camOffset)
		put("bodyYawToCamera", row.yawDiff, L.yawDiff and row.yawDiff and math.abs(L.yawDiff - row.yawDiff) < 2)
		if rel then put("camFromHead", U.cfs(rel), L.rel and not U.cfDiff(L.rel, rel)) L.rel = rel end
		if trel and tool then put("camFromTorso", U.cfs(trel), L.trel and not U.cfDiff(L.trel, trel)) L.trel = trel end
		if rs then put("RightShoulder.C0", U.cfs(rs.C0), L.rs and not U.cfDiff(L.rs, rs.C0)) L.rs = rs.C0 end
		if ls then put("LeftShoulder.C0", U.cfs(ls.C0), L.ls and not U.cfDiff(L.ls, ls.C0)) L.ls = ls.C0 end
		if hm then
			put("HandleMotor", hm.Name .. " C0 " .. U.cfs(hm.C0) .. " C1 " .. U.cfs(hm.C1), L.hm and L.hmName == hm.Name and not U.cfDiff(L.hm, hm.C0))
			L.hm, L.hmName = hm.C0, hm.Name
			local p1 = hm.Part1
			if p1 then put("weaponFromCamera", U.cfs(c.CFrame:ToObjectSpace(p1.CFrame)), L.wc and not U.cfDiff(L.wc, c.CFrame:ToObjectSpace(p1.CFrame))) L.wc = c.CFrame:ToObjectSpace(p1.CFrame) end
		end
		put("pitch", row.pitch, L.pitch and math.abs(L.pitch - row.pitch) < 2)
		-- (a press's effect on the view: FOV / first person / mouse lock)
		if L.fov and L.fov ~= row.fov then U.after("FOV " .. tostring(row.fov)) end
		if L.fp ~= nil and L.fp ~= row.fp then U.after("firstPerson " .. tostring(row.fp)) end
		if L.mouse and L.mouse ~= row.mouse then U.after("mouse " .. row.mouse) end
		for k, v in row do if k ~= "t" then L[k] = v end end
		if changed then
			if tool then out[#out + 1] = "anims=" .. table.concat(U.playing(U.myAn()), ",") end
			cap(E.view, out, 25000)
		end
		-- (per tool: how much of the time in first person, the FOVs, the poses)
		local key = row.tool or "(nothing)"
		local V = E.viewSum[key]
		if not V then V = { n = 0, fp = 0, fov = {}, zoom = {}, mouse = {} } E.viewSum[key] = V end
		V.n = V.n + 1
		if fp then V.fp = V.fp + 1 end
		U.inc(V.fov, tostring(row.fov))
		U.inc(V.mouse, row.mouse)
		cap(V.zoom, row.zoom, 400)
	end
	function U.playerCam()
		local o = {}
		for _, k in { "CameraMode", "CameraMinZoomDistance", "CameraMaxZoomDistance", "DevComputerCameraMode", "DevTouchCameraMode", "DevEnableMouseLock",
			"DevComputerMovementMode", "DevTouchMovementMode", "AutoJumpEnabled" } do
			o[k] = lit(gp(LP, k))
		end
		local sp2 = game:GetService("StarterPlayer")
		for _, k in { "CameraMode", "CameraMaxZoomDistance", "CameraMinZoomDistance", "DevComputerCameraMovementMode", "EnableMouseLockOption", "CharacterWalkSpeed", "LoadCharacterAppearance" } do
			o["StarterPlayer." .. k] = lit(gp(sp2, k))
		end
		return o
	end

	-------------------------------------------------------------------------------------------------- inputs: what each press did
	function U.guiAt(x, y)
		local ok, list = pcall(PG.GetGuiObjectsAtPosition, PG, x, y)
		if not ok then return nil end
		local o = {}
		for _, g2 in list do
			if #o >= 3 then break end
			if not X.uiMine(g2) then o[#o + 1] = sp(g2, 3) end
		end
		return #o > 0 and table.concat(o, " | ") or nil
	end
	function U.inputName(io)
		local t = io.UserInputType
		if t == Enum.UserInputType.Keyboard or t == Enum.UserInputType.Gamepad1 then return io.KeyCode.Name end
		return t.Name
	end
	function U.inputEv(io, gp2, down)
		local t = io.UserInputType
		if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.MouseWheel and not down then return end
		if t == Enum.UserInputType.Focus or t == Enum.UserInputType.TextInput then return end
		local ch = me()
		local tool = ch and ch:FindFirstChildOfClass("Tool")
		local shots = tool and tool:FindFirstChild("ShotsLoaded")
		local torso = ch and ch:FindFirstChild("Torso")
		local name = U.inputName(io)
		if t == Enum.UserInputType.Touch and not down then
			-- (only lifts after a recorded touch)
			if not E.touchDown then return end
			E.touchDown = nil
		end
		local e = {
			t = T(), what = (down and "↓ " or "↑ ") .. name, processed = gp2, tool = tool and tool.Name or nil,
			fp = torso and torso.LocalTransparencyModifier >= 0.98 or nil, fov = workspace.CurrentCamera and rd(workspace.CurrentCamera.FieldOfView, 1),
			shots = shots and shots.Value or nil, before = tool and U.playing(U.myAn()) or nil, after = {},
		}
		if t == Enum.UserInputType.Touch then
			e.gui = U.guiAt(io.Position.X, io.Position.Y)
			if down then E.touchDown = true end
		elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 then
			e.gui = gp2 and U.guiAt(io.Position.X, io.Position.Y) or nil
		end
		if cap(E.inputs, e, 6000) then E.lastInput = e end
	end
	-- (what followed the last press within 1.2s: sends, animations, ammo, FOV)
	function U.after(what)
		local e = E.lastInput
		if not e or now() - (S.t0 + e.t) > 1.2 or #e.after >= 14 then return end
		e.after[#e.after + 1] = fn(T() - e.t, 3) .. "s " .. what
		-- (the flow: per tool, "<what it was doing> + <press> → <first send>")
		local pre = "⇢ "
		if string.sub(what, 1, #pre) == pre and not e.flowed and e.tool then
			e.flowed = true
			local k = e.tool .. " :: [" .. table.concat(e.before or {}, ",") .. "] shots=" .. tostring(e.shots) .. " + " .. e.what .. " → " .. string.sub(what, #pre + 1, #pre + 60)
			U.inc(E.flows, k)
		end
	end
	function U.casSnap(why)
		local ok, info = pcall(game:GetService("ContextActionService").GetAllBoundActionInfo, game:GetService("ContextActionService"))
		if not ok then return end
		local o = {}
		for name, i in pairs(info) do
			local ins = {}
			for _, x in i.inputTypes or {} do ins[#ins + 1] = tostring(x) end
			o[#o + 1] = name .. " [" .. table.concat(ins, ",") .. "] prio " .. tostring(i.priorityLevel) .. (i.createTouchButton and " touch" or "")
		end
		table.sort(o)
		cap(E.cas, { T(), why, o }, 120)
	end

	-------------------------------------------------------------------------------------------------- particles / effects / tweens / sounds
	local FXCLASS = { ParticleEmitter = true, Beam = true, Trail = true, Fire = true, Smoke = true, Sparkles = true, Explosion = true, PointLight = true,
		SpotLight = true, SurfaceLight = true, Highlight = true }
	function U.isVisual(i)
		local x = i
		while x and x ~= workspace do
			if x:FindFirstChild("Orig") and x.Parent == workspace.CurrentCamera then return true end
			x = x.Parent
		end
		return false
	end
	function U.fxEmit(inst, count)
		local tex = gp(inst, "Texture")
		local key = inst.Name .. " | " .. tostring(tex)
		local F = E.fx[key]
		if not F then
			if #E.fxOrder >= 400 then return end
			F = { name = inst.Name, tex = tostring(tex), n = 0, total = 0, first = T(), paths = {}, times = {}, counts = {} }
			E.fx[key] = F
			E.fxOrder[#E.fxOrder + 1] = key
			-- (the emitter itself, every property; and what it sits in)
			X.job(function() F.tree = U.snapOf(inst, 40) F.host = inst.Parent and U.snapOf(inst.Parent, 120) or nil end)
		end
		F.n = F.n + 1
		F.total = F.total + (tonumber(count) or 0)
		local ch = U.charOf(inst)
		local path = ch and (U.nameOf(ch) .. "'s " .. sp(inst, 3)) or sp(inst, 4)
		path = string.gsub(path, "%d%d%d%d%d+", "#")
		U.inc(F.paths, path)
		U.inc(F.counts, tostring(count))
		cap(F.times, rd(T(), 2), 300)
	end
	function U.fxRoot(i)
		local x = i
		while x.Parent and x.Parent ~= workspace and x.Parent ~= workspace.CurrentCamera and x.Parent.Parent ~= workspace do x = x.Parent end
		return x
	end
	function U.fxAdded(d)
		if not FXCLASS[d.ClassName] then return end
		if U.charOf(d) or U.isVisual(d) then return end
		local root = U.fxRoot(d)
		if E.fxSeen[root] then return end
		E.fxSeen[root] = true
		local sig = root.ClassName .. " " .. string.gsub(root.Name, "%d%d%d%d%d+", "#") .. " in " .. (root.Parent and root.Parent.Name or "?")
		local R = E.fxRoots[sig]
		if not R then
			if #E.fxRootOrder >= 300 then return end
			R = { sig = sig, n = 0, first = T(), life = {}, times = {}, kinds = {} }
			E.fxRoots[sig] = R
			E.fxRootOrder[#E.fxRootOrder + 1] = sig
			task.delay(0.05, function() X.job(function() if root.Parent then R.tree = U.snapOf(root, 500) end end) end)
		end
		R.n = R.n + 1
		U.inc(R.kinds, d.ClassName .. " " .. d.Name)
		cap(R.times, rd(T(), 2), 200)
		local born = now()
		local pos = posOf(root)
		if pos and #R.times <= 40 then
			local pl, dist = U.nearest(pos)
			R.near = R.near or {}
			cap(R.near, { rd(T(), 2), U.v3(pos), pl and pl.Name or nil, dist and rd(dist, 1) or nil }, 40)
		end
		local c
		c = root.AncestryChanged:Connect(function(_, p)
			if p == nil then
				c:Disconnect()
				cap(R.life, rd(now() - born, 2), 300)
			end
		end)
	end
	function U.tween(inst, info, goals)
		if typeof(info) ~= "TweenInfo" or type(goals) ~= "table" then return end
		if inst:IsDescendantOf(PG) then return end
		local gl = {}
		for k, v in pairs(goals) do gl[#gl + 1] = tostring(k) .. "=" .. ser(v) end
		table.sort(gl)
		local key = inst.ClassName .. " " .. string.gsub(inst.Name, "%d%d%d%d%d+", "#")
		U.inc(E.tweenN, key)
		if (E.tweenN[key] or 0) <= 25 then
			local ch = U.charOf(inst)
			cap(E.tweens, { T(), (ch and (U.nameOf(ch) .. "'s ") or "") .. sp(inst, 4), table.concat(gl, " "), rd(info.Time, 3), info.EasingStyle.Name, info.EasingDirection.Name,
				rd(info.DelayTime, 3), info.RepeatCount, info.Reverses }, 6000)
		end
	end
	function U.sound(s)
		if E.sndSeen[s] or #E.soundOrder > 6000 then return end
		E.sndSeen[s] = true
		conn(s.Played, function()
			if not S.on then return end
			local id = tostring(aid(s.SoundId) or s.SoundId)
			local Q = E.sounds[id]
			if not Q then
				if #E.soundOrder >= 1500 then return end
				Q = { id = id, name = s.Name, n = 0, where = {}, vol = rd(s.Volume, 2), speed = rd(s.PlaybackSpeed, 3), group = s.SoundGroup and s.SoundGroup.Name or nil,
					looped = s.Looped, roll = rd(gp(s, "RollOffMaxDistance") or 0, 0), first = T(), len = rd(s.TimeLength, 2) }
				E.sounds[id] = Q
				E.soundOrder[#E.soundOrder + 1] = id
			end
			Q.n = Q.n + 1
			local ch = U.charOf(s)
			local w = ch and ((ch == me() and "you" or "a player") .. ": " .. sp(s, 2)) or string.gsub(sp(s, 3), "%d%d%d%d%d+", "#")
			U.inc(Q.where, w)
		end)
	end
	function U.lightWatch()
		for _, o in LIGHT:GetChildren() do
			local props = ({ ColorCorrectionEffect = { "TintColor", "Saturation", "Contrast", "Brightness", "Enabled" }, BlurEffect = { "Size", "Enabled" },
				Atmosphere = { "Density", "Haze", "Color", "Decay" }, BloomEffect = { "Intensity", "Size", "Threshold", "Enabled" },
				SunRaysEffect = { "Intensity", "Spread", "Enabled" }, DepthOfFieldEffect = { "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity", "Enabled" } })[o.ClassName]
			for _, p in props or {} do
				local last = 0
				conn(o:GetPropertyChangedSignal(p), function()
					if not S.on or now() - last < 0.1 then return end
					last = now()
					cap(E.light, { T(), o.Name .. "." .. p, lit(gp(o, p)) }, 6000)
				end)
			end
		end
		for _, p in { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "FogEnd", "FogColor", "ExposureCompensation" } do
			local last = 0
			conn(LIGHT:GetPropertyChangedSignal(p), function()
				if not S.on or now() - last < 0.5 then return end
				last = now()
				cap(E.light, { T(), "Lighting." .. p, lit(gp(LIGHT, p)) }, 6000)
			end)
		end
	end

	-------------------------------------------------------------------------------------------------- the sappers' buildings
	function U.blueprints()
		local ga = REP:FindFirstChild("GameAssets")
		local w = ga and ga:FindFirstChild("World")
		local b = w and w:FindFirstChild("Buildings")
		if not b then return end
		for _, m in b:GetChildren() do
			if #E.blueprints >= 60 then break end
			X.check()
			local vals = {}
			for _, v in m:GetDescendants() do
				if v:IsA("ValueBase") or v:IsA("Configuration") then
					local ok, val = pcall(function() return v.Value end)
					vals[#vals + 1] = sp(v, 3) .. (ok and (" = " .. ser(val)) or "") .. (next(v:GetAttributes()) and (" " .. deep(v:GetAttributes(), 2)) or "")
				end
			end
			E.blueprints[#E.blueprints + 1] = { name = m.Name, class = m.ClassName, attrs = m:GetAttributes(), values = vals, tree = U.snapOf(m, 1500) }
		end
	end
	function U.ownerOf(b)
		local x = b
		while x and x.Parent and x.Parent.Name ~= "Buildings" do x = x.Parent end
		local id = x and tonumber(x.Name)
		local pl = id and P:GetPlayerByUserId(id)
		return pl and pl.Name or (x and x.Name) or "?", x
	end
	function U.nearZombies(pos, n)
		local L = {}
		for _, A in pairs(S.agents) do
			if A.root and not A.dead then
				local d = (A.root.Position - pos).Magnitude
				if d < 18 then L[#L + 1] = { d, A } end
			end
		end
		table.sort(L, function(x, y) return x[1] < y[1] end)
		local o = {}
		for i = 1, math.min(n or 3, #L) do o[#o + 1] = L[i][2].kind .. "#" .. L[i][2].id .. " " .. L[i][2].state .. " @" .. fn(L[i][1], 1) end
		return o
	end
	function U.building(b)
		if E.bSeen[b] or not (b:IsA("Model") or b:IsA("BasePart")) then return end
		E.bSeen[b] = true
		local owner = U.ownerOf(b)
		local pos = posOf(b)
		local B = { name = b.Name, owner = owner, at = T(), pos = pos and U.v3(pos), attrs = b:GetAttributes(), ev = {}, id = #E.buildOrder + 1, model = b }
		cap(E.buildOrder, B, 1500)
		local ty = E.buildTypes[b.Name]
		if not ty then
			ty = { n = 0 }
			E.buildTypes[b.Name] = ty
			task.delay(0.3, function() X.job(function() if b.Parent then ty.tree = U.snapOf(b, 1500) end end) end)
		end
		ty.n = ty.n + 1
		local function ev(what, extra) cap(B.ev, { T(), what, extra }, 200) end
		ev("placed by " .. owner, pos and U.nearZombies(pos) or nil)
		local function val(v)
			if not v:IsA("ValueBase") then return end
			local okv, last = pcall(function() return v.Value end)
			conn(v.Changed, function()
				if not S.on then return end
				local ok2, nv = pcall(function() return v.Value end)
				local extra = nil
				if type(nv) == "number" and type(last) == "number" and nv < last and pos then extra = U.nearZombies(pos) end
				ev(sp(v, 2) .. " " .. ser(okv and last or "?") .. " → " .. ser(ok2 and nv or "?"), extra)
				last = nv
			end)
		end
		for _, v in b:GetDescendants() do val(v) end
		conn(b.DescendantAdded, function(d) if S.on then val(d) if not d:IsA("BasePart") then ev("+ " .. d.ClassName .. " " .. d.Name) end end end)
		conn(b.AttributeChanged, function(k) if S.on then ev("@" .. k .. " = " .. lit(b:GetAttribute(k))) end end)
		-- (it being built: its parts fading in, its transparency)
		local part = b:IsA("BasePart") and b or b:FindFirstChildWhichIsA("BasePart", true)
		if part then
			local lastT = part.Transparency
			conn(part:GetPropertyChangedSignal("Transparency"), function()
				if S.on and math.abs(part.Transparency - lastT) > 0.05 then lastT = part.Transparency ev("Transparency " .. fn(part.Transparency, 2)) end
			end)
		end
		conn(b.AncestryChanged, function(_, p)
			if p == nil and S.on then
				B.gone = T()
				ev("removed after " .. fn(T() - B.at, 1) .. "s", pos and U.nearZombies(pos) or nil)
			end
		end)
	end
	function U.watchBuildings()
		local bf = workspace:FindFirstChild("Buildings")
		if not bf then return end
		local function folder(f)
			for _, b in f:GetChildren() do pcall(U.building, b) end
			conn(f.ChildAdded, function(b) if S.on then task.defer(function() pcall(U.building, b) end) end end)
		end
		for _, f in bf:GetChildren() do
			if f:IsA("Folder") then folder(f) else pcall(U.building, f) end
		end
		conn(bf.ChildAdded, function(f)
			if not S.on then return end
			if f:IsA("Folder") then folder(f) else task.defer(function() pcall(U.building, f) end) end
		end)
	end

	-------------------------------------------------------------------------------------------------- grabs / pins / struggles
	-- (remotes the server keeps on characters - GrabRemote and the like: what it tells you, what you answer)
	function U.charRemotes(ch, R)
		for _, d in ch:GetDescendants() do pcall(U.charRemote, d, ch, R) end
		conn(ch.DescendantAdded, function(d) pcall(U.charRemote, d, ch, R) end)
	end
	function U.charRemote(d, ch, R)
		if E.crSeen[d] then return end
		if not (d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" or d:IsA("RemoteFunction")) then return end
		if d:FindFirstAncestorOfClass("Tool") then return end
		E.crSeen[d] = true
		if GAME.outRemotes then GAME.outRemotes[d] = true end
		U.inc(E.charRemotes, d.Name .. " (" .. d.ClassName .. ")")
		if d:IsA("RemoteFunction") then return end
		conn(d.OnClientEvent, function(...)
			if not S.on then return end
			local a = table.pack(...)
			local txt = U.args(a, a.n, 800)
			cap(S.events, { T(), "⇠", U.nameOf(ch) .. "." .. d.Name, txt }, 30000)
			if ch == me() then
				U.after("⇠ " .. d.Name .. " " .. string.sub(txt, 1, 60))
				pcall(U.grabEvent, d.Name, a)
			end
		end)
	end
	function U.grabEvent(remote, a)
		local kind = tostring(a[1])
		local zombie = typeof(a[2]) == "Instance" and a[2] or nil
		local G = E.grab
		if kind == "Grabbed" and not G then
			local A = zombie and S.agents[zombie]
			local ch = me()
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			G = { t = T(), remote = remote, mode = a[3] ~= nil and ser(a[3]) or nil, zombie = zombie, zkind = A and A.kind or (zombie and tostring(zombie:GetAttribute("Type"))),
				zid = A and A.id, zstate = A and A.state, hp = h and rd(h.Health, 1), ev = {}, samples = {}, args = U.args(a, a.n, 300) }
			E.grab = G
			cap(E.grabs, G, 200)
		end
		if G then
			cap(G.ev, { T(), "⇠ " .. remote .. " " .. U.args(a, a.n, 300) }, 400)
			if zombie and kind == "Grabbed" and zombie ~= G.zombie then G.others = (G.others or 0) + 1 end
			if kind == "Ungrabbed" then G.ended = T() G.how = "Ungrabbed" E.grab = nil end
		else
			-- (stuns, mauls, kills... outside a grab)
			cap(E.grabs, { t = T(), remote = remote, mode = kind, args = U.args(a, a.n, 300), single = true, ev = {}, samples = {} }, 200)
		end
	end
	-- (during a grab, 10 a second: where the zombie holds you, your body, the camera)
	function U.grabTick()
		local G = E.grab
		if not G then return end
		local ch = me()
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if not (root and h) then return end
		if h.Health <= 0 then G.ended = T() G.how = "died" E.grab = nil return end
		if T() - G.t > 30 then G.ended = T() G.how = "(no Ungrabbed after 30s)" E.grab = nil return end
		local z = G.zombie
		local zr = z and z.Parent and (z:FindFirstChild("HumanoidRootPart") or z.PrimaryPart)
		local A = z and S.agents[z]
		local c = workspace.CurrentCamera
		local vis = nil
		if A and A.visual then
			local an = A.visual:FindFirstChildWhichIsA("Animator", true)
			vis = table.concat(U.playing(an, Enum.AnimationPriority.Idle.Value), ",")
		end
		cap(G.samples, {
			rd(T() - G.t, 2), zr and U.cfs(root.CFrame:ToObjectSpace(zr.CFrame)) or "nil", A and A.state or "?", rd(h.Health, 1), rd(h.WalkSpeed, 1),
			tostring(h.AutoRotate), tostring(root.Anchored), rd(root.AssemblyLinearVelocity.Magnitude, 1), c and c.CameraType.Name or "?",
			c and U.cfs(root.CFrame:ToObjectSpace(c.CFrame)) or "nil", table.concat(U.playing(U.myAn(), Enum.AnimationPriority.Idle.Value), ","), vis or "",
		}, 400)
	end
	-- (any player: a zombie going into a grab-type state on someone)
	local GRABSTATES = { Grab = true, Struggle = true, Eat = true, Pushed = true, Attack = true, Tackle = true, ClawTackle = true, ClawVictim = true,
		VomitTackle = true, VomitVictim = true, Kill = true, ClawKill = true, VomitKill = true, StationaryEat = true, Execute = true }
	function U.zGrab(A, was, v, pl, d)
		if not (GRABSTATES[v] or GRABSTATES[was]) then return end
		local key = A.agent
		local Gz = E.zgrabs[key]
		if GRABSTATES[v] then
			if not Gz then
				Gz = { t = T(), kind = A.kind, id = A.id, victim = pl and pl.Name or "?", dist = d and rd(d, 1), seq = {} }
				E.zgrabs[key] = Gz
				E.zgrabList = E.zgrabList or {}
				cap(E.zgrabList, Gz, 1500)
			end
			local vr = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			cap(Gz.seq, { rd(T() - Gz.t, 2), v, d and rd(d, 1) or nil, (vr and A.root) and U.cfs(vr.CFrame:ToObjectSpace(A.root.CFrame)) or nil }, 40)
		elseif Gz then
			cap(Gz.seq, { rd(T() - Gz.t, 2), "→ " .. v }, 40)
			Gz.dur = rd(T() - Gz.t, 2)
			E.zgrabs[key] = nil
		end
	end

	-------------------------------------------------------------------------------------------------- other players' weapons
	function U.oppTool(pl, t)
		if E.otSeen[t] then return end
		E.otSeen[t] = true
		local key = pl.Name .. " · " .. t.Name
		for _, d in t:GetDescendants() do
			if d:IsA("ValueBase") and (d.Name == "ShotsLoaded" or d.Name == "ReloadStage") then
				conn(d.Changed, function() if S.on then cap(E.oppAmmo, { T(), key, d.Name, ser(d.Value) }, 6000) end end)
				conn(d.AttributeChanged, function(k) if S.on then cap(E.oppAmmo, { T(), key, d.Name .. "@" .. k, ser(d:GetAttribute(k)) }, 6000) end end)
			end
			if d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" then
				conn(d.OnClientEvent, function(...)
					if not S.on then return end
					local a = table.pack(...)
					cap(E.oppTraffic, { T(), key, "⇠ " .. d.Name, U.args(a, a.n, 300) }, 4000)
				end)
			end
		end
		conn(t.AttributeChanged, function(k) if S.on then cap(E.oppAmmo, { T(), key, "tool@" .. k, ser(t:GetAttribute(k)) }, 6000) end end)
	end
	-- (5 a second: each other armed player's arms / neck / weapon joint, when they change - their aim pose as everyone sees it)
	function U.poseTick()
		for _, pl in P:GetPlayers() do
			if pl ~= LP then
				local ch = pl.Character
				local tool = ch and ch:FindFirstChildOfClass("Tool")
				local torso = ch and ch:FindFirstChild("Torso")
				if tool and torso then
					local R = E.pose[pl.Name]
					if not R then R = { last = {}, rows = {} } E.pose[pl.Name] = R end
					local out, changed = { T(), tool.Name }, false
					for _, jn in { "Right Shoulder", "Left Shoulder", "Neck" } do
						local j = torso:FindFirstChild(jn)
						if j and j:IsA("Motor6D") then
							if not R.last[jn] or U.cfDiff(R.last[jn], j.C0) then changed = true R.last[jn] = j.C0 out[#out + 1] = jn .. ".C0=" .. U.cfs(j.C0) end
						end
					end
					local hm = U.handleMotor(ch)
					if hm and (not R.last.hm or U.cfDiff(R.last.hm, hm.C0)) then changed = true R.last.hm = hm.C0 out[#out + 1] = hm.Name .. ".C0=" .. U.cfs(hm.C0) end
					local an = ch:FindFirstChildOfClass("Humanoid") and ch:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
					if changed then
						out[#out + 1] = "anims=" .. table.concat(U.playing(an), ",")
						cap(R.rows, out, 3000)
					end
				end
			end
		end
	end
	-- (a third-person sound the server played on someone's weapon: whose, which)
	function U.oppSound(snd, group)
		if typeof(snd) ~= "Instance" then return end
		local ch = U.charOf(snd)
		local who = ch and U.nameOf(ch) or "?"
		local tool = ch and ch:FindFirstChildOfClass("Tool")
		U.inc(E.oppSounds, who .. " · " .. (tool and tool.Name or "?") .. " · " .. snd.Name .. " " .. tostring(aid(gp(snd, "SoundId"))) .. (group and (" [" .. tostring(group) .. "]") or ""))
	end

	-------------------------------------------------------------------------------------------------- the game's own calls (hooks)
	function U.hkExt(kind, inst, a, b2, t)
		if kind == "Emit" then
			if typeof(inst) == "Instance" then pcall(U.fxEmit, inst, a) U.after("✸ Emit " .. inst.Name) end
		elseif kind == "Create" then
			if typeof(inst) == "Instance" then pcall(U.tween, inst, a, b2) end
		elseif kind == "Track" then
			-- (Play / Stop / AdjustSpeed / AdjustWeight by the game's code: fade times, weights, speeds - on you and on zombies)
			if typeof(inst) ~= "Instance" then return end
			local id = aid(inst.Animation and inst.Animation.AnimationId)
			-- (a track has no parent: whose it is, by what's playing on your animator / its animation's name)
			local who = "other"
			local myAn = U.myAn()
			local okP, mine = pcall(function() return myAn and table.find(myAn:GetPlayingAnimationTracks(), inst) end)
			local nm = U.animName(id) or (inst.Animation and inst.Animation.Name) or tostring(id)
			if okP and mine then who = "you"
			elseif string.find(nm, "^Zombie/") then who = "zombie"
			end
			local key = who .. " " .. b2 .. " " .. nm
			E.callN = E.callN or {}
			U.inc(E.callN, key)
			if (who == "you" or E.callN[key] <= 6) then
				cap(E.calls, { t and rd(t - S.t0, 3) or T(), who, b2, nm, U.args(a or {}, a and a.n, 120) }, 8000)
			end
			if who == "you" and b2 == "Play" then U.after("▶ " .. nm) end
		elseif kind == "Query" then
			-- (the game's raycasts / overlap checks: which script, from where, what they found)
			local m, r, scr = b2[1], b2[2], b2[3]
			local sn = scr and sp(scr, 4) or "?"
			U.inc(E.qScripts, sn .. " · " .. tostring(m))
			if (E.qScripts[sn .. " · " .. tostring(m)] or 0) <= 30 then
				local hit = nil
				if typeof(r) == "RaycastResult" then hit = sp(r.Instance, 4) .. " @" .. U.v3(r.Position)
				elseif type(r) == "table" then hit = #r .. " parts" .. (r[1] and (": " .. sp(r[1], 3)) or "") end
				cap(E.queries, { t and rd(t - S.t0, 3) or T(), sn, m, U.args(a or {}, a and a.n, 300), hit or "nothing" }, 4000)
			end
		elseif kind == "Pivot" then
			if typeof(inst) ~= "Instance" then return end
			local ch = U.charOf(inst)
			if ch or inst:FindFirstChild("Orig") or (E.grab and inst == E.grab.zombie) then
				cap(E.pivots, { t and rd(t - S.t0, 3) or T(), ch and U.nameOf(ch) or sp(inst, 3), typeof(a) == "CFrame" and U.cfs(a) or ser(a) }, 3000)
			end
		elseif kind == "Out" or kind == "Sent" then
			if typeof(inst) == "Instance" then
				local first = a and a[1]
				U.after("⇢ " .. inst.Name .. (first ~= nil and (" " .. string.sub(ser(first), 1, 40)) or ""))
			end
		end
	end

	-------------------------------------------------------------------------------------------------- start / stop of the deep recorders
	function U.extStart()
		E.player = U.playerCam()
		conn(UIS.InputBegan, function(io, gp2) if S.on then pcall(U.inputEv, io, gp2, true) end end)
		conn(UIS.InputEnded, function(io, gp2) if S.on then pcall(U.inputEv, io, gp2, false) end end)
		pcall(U.casSnap, "start")
		task.delay(1, function() if S.on then pcall(U.hudSnap, "start") local ch = me() if ch then pcall(U.meSnap, ch) end end end)
		X.job(function() pcall(U.blueprints) end)
		pcall(U.watchBuildings)
		conn(workspace.ChildAdded, function(c) if S.on and c.Name == "Buildings" then pcall(U.watchBuildings) end end)
		pcall(U.lightWatch)
		-- (every new effect in the world, every sound)
		conn(workspace.DescendantAdded, function(d)
			if not S.on then return end
			if FXCLASS[d.ClassName] then task.defer(function() pcall(U.fxAdded, d) end)
			elseif d:IsA("Sound") then pcall(U.sound, d) end
		end)
		X.job(function()
			for _, root in { workspace, SND } do
				for _, d in root:GetDescendants() do
					if d:IsA("Sound") then pcall(U.sound, d) end
				end
				X.check()
			end
		end)
		conn(SND.DescendantAdded, function(d) if S.on and d:IsA("Sound") then pcall(U.sound, d) end end)
		-- (the camera's own children that aren't zombies: viewmodels, effects, previews)
		local function camKid(m)
			if E.ckSeen[m] or m:FindFirstChild("Orig") then return end
			E.ckSeen[m] = true
			task.delay(0.2, function()
				if m.Parent and not m:FindFirstChild("Orig") and #E.camKids < 40 then
					X.job(function() cap(E.camKids, { T(), m.Name, m.ClassName, U.snapOf(m, 1200) }, 40) end)
				end
			end)
		end
		local cam = workspace.CurrentCamera
		if cam then
			for _, m in cam:GetChildren() do if not m:IsA("Model") or not m:FindFirstChild("Orig") then camKid(m) end end
			conn(cam.ChildAdded, function(m) if S.on then camKid(m) end end)
		end
		-- (the server's third-person weapon sounds: whose)
		local rm = REP:FindFirstChild("Remotes")
		local psi = rm and rm:FindFirstChild("PlayServerSoundInstance")
		if psi then conn(psi.OnClientEvent, function(snd, _, group) if S.on then pcall(U.oppSound, snd, group) end end) end
		-- (players' camera settings changing)
		for _, k in { "CameraMode", "CameraMinZoomDistance", "CameraMaxZoomDistance" } do
			conn(LP:GetPropertyChangedSignal(k), function() if S.on then cap(E.view, { T(), "player." .. k .. "=" .. lit(gp(LP, k)) }, 25000) end end)
		end
		-- (20 a second: the view; 10: a grab; 5: others' poses)
		local a1, a2, a3 = 0, 0, 0
		conn(RS.RenderStepped, function(dt)
			if not S.on then return end
			a1, a2, a3 = a1 + dt, a2 + dt, a3 + dt
			if a1 >= 0.05 then a1 = 0 pcall(U.viewTick) end
			if a2 >= 0.1 then a2 = 0 pcall(U.grabTick) end
			if a3 >= 0.2 then a3 = 0 pcall(U.poseTick) pcall(U.buildTick) end
		end)
	end

	-------------------------------------------------------------------------------------------------- write-ups
	function S.viewText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "first person / camera / inputs")
		a("-- How Powder's view works: its FirstPersonController drives YOUR OWN arms and weapon from the camera - each frame, while")
		a("-- armed, the shoulders' C0 and the weapon's HandleWeld C0 are set from Torso:ToObjectSpace(camera * VOffset); first person =")
		a("-- the torso's LocalTransparencyModifier ≥ 0.98; ADS lerps to the weapon's AimOffset and FOV 70 → its ADS_FOV. View = every")
		a("-- change (20/s): firstPerson, fov, zoom (camera→focus), camType, mouse (MouseBehavior), sensitivity, autoRotate, cameraOffset,")
		a("-- bodyYawToCamera (°), pitch, camFromHead / camFromTorso, RightShoulder.C0 / LeftShoulder.C0, HandleMotor C0/C1, weaponFromCamera,")
		a("-- anims (yours playing, Action+). CFrames as {x,y,z | rx,ry,rz°}.")
		a("-- Inputs: each press / release (keys, mouse, touches with the button under the finger), what you held, its shots loaded, what")
		a("-- was playing, then what followed within 1.2s (your sends ⇢, animations started ▶, server replies ⇠, emits ✸, ammo, FOV).")
		a("-- Flows: per weapon, '[what was playing] shots=N + press → what you sent' with counts - how the weapon actually works.")
		a("return {")
		a("\tPlayerCamera = " .. deep(E.player or {}, 3) .. ",")
		a("\tByTool = {")
		for k, V in pairs(E.viewSum or {}) do
			a(string.format("\t\t[%s] = { Samples = %d, FirstPersonShare = %s, FOV = %s, Mouse = %s, Zoom = %s },", qs(k), V.n, fn(V.fp / math.max(V.n, 1), 3), cnt(V.fov), cnt(V.mouse), U.stat(V.zoom)))
		end
		a("\t},")
		a("\tFlows = " .. cnt(E.flows or {}) .. ",")
		a("\tBoundActions = {")
		for _, r in E.cas or {} do a("\t\t{ " .. fn(r[1], 2) .. ", " .. qs(r[2]) .. ", " .. deep(r[3], 2) .. " },") end
		a("\t},")
		a("\tInputs = {")
		for _, e in E.inputs or {} do
			a(string.format("\t\t{ At = %s, Input = %s, GameProcessed = %s, Gui = %s, Tool = %s, FirstPerson = %s, FOV = %s, Shots = %s, Playing = %s, Then = %s },",
				fn(e.t, 3), qs(e.what), tostring(e.processed), e.gui and qs(e.gui) or "nil", e.tool and qs(e.tool) or "nil", tostring(e.fp), tostring(e.fov),
				tostring(e.shots), deep(e.before or {}, 2), deep(e.after, 2)))
		end
		a("\t},")
		a("\tView = {")
		for _, r in rows(E.view or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		pcall(U.hudText, a)
		a("\tCameraChildren = { -- (not zombies: viewmodels / previews / effects the game put in the camera)")
		for _, k in E.camKids or {} do
			a("\t\t{ At = " .. fn(k[1], 2) .. ", Name = " .. qs(k[2]) .. ", Class = " .. qs(k[3]) .. ", Tree = ")
			treeText(a, k[4], "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.fxText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "particles / effects / tweens / sounds / lighting")
		a("-- Emitters: every ParticleEmitter :Emit()ted (by name + texture): times, counts per call, where (whose / which path), the emitter")
		a("-- as a builder (every property) and what it sits in. EffectRoots: every effect (emitters, beams, trails, lights, fire, smoke,")
		a("-- explosions, highlights) that appeared in the world outside characters / zombie bodies: its root as a builder, how long it")
		a("-- lived, what it held, where and who was nearest. Tweens: TweenService on world objects. Sounds: every sound played (id, name,")
		a("-- where, volume, speed, group, length). Lighting: post-effects / lighting changing over time.")
		a(X.TREEHEADER)
		a("return {")
		a("\tEmitters = {")
		for _, k in E.fxOrder or {} do
			local F = E.fx[k]
			a(string.format("\t\t[%s] = { Calls = %d, Total = %s, First = %s, Counts = %s, Where = %s, Times = %s, Emitter = ", qs(k), F.n, fn(F.total), fn(F.first, 2), cnt(F.counts), cnt(F.paths), deep(F.times, 2)))
			treeText(a, F.tree, "\t\t\t")
			a("\t\t\t, Host = ")
			treeText(a, F.host, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tEffectRoots = {")
		for _, k in E.fxRootOrder or {} do
			local R = E.fxRoots[k]
			a(string.format("\t\t[%s] = { N = %d, First = %s, Life = %s, Holds = %s, Near = %s, Times = %s, Tree = ", qs(k), R.n, fn(R.first, 2), U.stat(R.life), cnt(R.kinds), deep(R.near or {}, 3), deep(R.times, 2)))
			treeText(a, R.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tTweenCounts = " .. cnt(E.tweenN or {}) .. ",")
		a("\tTweens = { -- { At, target, goals, time, style, direction, delay, repeats, reverses }")
		for _, r in rows(E.tweens or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tSounds = {")
		for _, id in E.soundOrder or {} do
			local Q = E.sounds[id]
			a(string.format("\t\t[%s] = { Name = %s, Played = %d, Volume = %s, Speed = %s, Group = %s, Looped = %s, RollOffMax = %s, Length = %s, First = %s, Where = %s },",
				qs(id), qs(Q.name), Q.n, fn(Q.vol, 2), fn(Q.speed, 3), qs(Q.group or ""), tostring(Q.looped), fn(Q.roll, 0), fn(Q.len, 2), fn(Q.first, 2), cnt(Q.where)))
		end
		a("\t},")
		a("\tLighting = {")
		for _, r in rows(E.light or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.buildText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "buildings (sappers)")
		a("-- Blueprints: GameAssets.World.Buildings (what a sapper can build: its model as a builder, its values / attributes).")
		a("-- Placed: every building that appeared in workspace.Buildings (folders per builder's UserId): who, where, its values over time")
		a("-- (health / progress - each drop with the zombies within 18 studs: kind#id state @distance), parts fading in, when it went.")
		a("-- Your hammer's traffic (PlaceBuilding / Repair / SwapMode...) is in _weapons (Tools[...].Traffic) and _events.")
		a("-- (3.39) Zombies on it (5/s, its box + 2 studs): 'on it' (state, speed, hp, where on it), its damage there ('a player's hit' if a")
		a("-- shot / swing / gib was on it within 1.5s - otherwise the building did it), its state changes there, 'off after' (time, hp, states,")
		a("-- speed), dying on it; zombies changing state within 6 studs ('beside it'). ZombiesOnIt / ByKind / DiedOnIt / DamageOnIt sum it up.")
		a(X.TREEHEADER)
		a("return {")
		a("\tBlueprints = {")
		for _, b in E.blueprints or {} do
			a("\t\t{ Name = " .. qs(b.name) .. ", Class = " .. qs(b.class) .. ", Attributes = " .. deep(b.attrs, 3) .. ", Values = " .. deep(b.values, 3) .. ", Tree = ")
			treeText(a, b.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tPlacedTypes = {")
		for k, ty in pairs(E.buildTypes or {}) do
			a("\t\t[" .. qs(k) .. "] = { N = " .. ty.n .. ", Tree = ")
			treeText(a, ty.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tPlaced = {")
		for _, B in E.buildOrder or {} do
			a(string.format("\t\t{ Id = %d, Name = %s, Owner = %s, At = %s, Gone = %s, Pos = %s, Size = %s, Attributes = %s, ZombiesOnIt = %s, ByKind = %s, DiedOnIt = %s, DamageOnIt = %s, TimeOnIt = %s, DamagePerVisit = %s, Events = {",
				B.id, qs(B.name), qs(B.owner), fn(B.at, 2), B.gone and fn(B.gone, 2) or "nil", B.pos or "nil", B.size and U.v3(B.size) or "nil", deep(B.attrs or {}, 3),
				tostring(B.zN or 0), cnt(B.zKinds or {}), tostring(B.zDied or 0), fn(B.zDmg or 0, 1), U.stat(B.zStats and B.zStats.time), U.stat(B.zStats and B.zStats.dmg)))
			for _, r in rows(B.ev) do a("\t\t\t" .. r .. ",") end
			a("\t\t} },")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.grabsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "grabs / pins / struggles")
		a("-- Powder's grabs: the server tells your character on its GrabRemote ('Grabbed', zombie, 'Struggle' / 'Overwelm'... / 'Ungrabbed',")
		a("-- 'Maul', 'MinorStun', 'MajorStun', 'SapperKill', 'BlockedSapper', 'CuirassierImpale'...); your client enters a Struggle state")
		a("-- (tools put away, speed 0, the Struggle / StruggleQuick animation, then PushAway) and sets the zombie's State to Struggle → Pushed.")
		a("-- YourGrabs: each one - its arguments, every event, and 10/s samples: { since, zombie root from your root, its state, your health,")
		a("-- walk speed, autoRotate, root anchored, your speed, camera type, camera from your root, your animations, the zombie's animations }.")
		a("-- AnyoneGrabbed: every zombie that went into a grab-type state (Grab / Struggle / Eat / Tackle / Attack / Vomit...) on anyone:")
		a("-- the sequence { since, state, distance, zombie root from the victim's root }. Pivots: the game's own PivotTo on characters /")
		a("-- zombie bodies. CharacterRemotes: the remotes the server keeps on characters.")
		a("return {")
		a("\tCharacterRemotes = " .. cnt(E.charRemotes or {}) .. ",")
		a("\tYourGrabs = {")
		for _, G in E.grabs or {} do
			a(string.format("\t\t{ At = %s, Remote = %s, Mode = %s, Args = %s, Zombie = %s, ZombieId = %s, ZombieState = %s, Health = %s, Ended = %s, How = %s, OtherZombies = %s, Events = %s, Samples = {",
				fn(G.t, 3), qs(G.remote or ""), qs(G.mode or ""), qs(G.args or ""), qs(G.zkind or ""), tostring(G.zid), qs(G.zstate or ""), tostring(G.hp),
				G.ended and fn(G.ended, 3) or "nil", qs(G.how or ""), tostring(G.others or 0), deep(G.ev, 3)))
			for _, r in rows(G.samples) do a("\t\t\t" .. r .. ",") end
			a("\t\t} },")
		end
		a("\t},")
		a("\tAnyoneGrabbed = {")
		for _, Gz in E.zgrabList or {} do
			a(string.format("\t\t{ At = %s, Zombie = %s, Id = %d, Victim = %s, Distance = %s, Duration = %s, Sequence = %s },", fn(Gz.t, 2), qs(Gz.kind), Gz.id, qs(Gz.victim),
				tostring(Gz.dist), tostring(Gz.dur), deep(Gz.seq, 3)))
		end
		a("\t},")
		a("\tPivots = {")
		for _, r in rows(E.pivots or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.othersText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "other players' weapons / game calls")
		a("-- Poses: each other armed player's Right / Left Shoulder, Neck and weapon joint C0s when they change (5/s) - their aim / reload /")
		a("-- swing pose as everyone sees it - with their animations. Ammo: their tools' ShotsLoaded / ReloadStage / attributes. Traffic:")
		a("-- what their tools' remotes said to you. ThirdPersonSounds: the server's PlayServerSoundInstance on their weapons.")
		a("-- AnimationCalls: the game's own Play / Stop / AdjustSpeed / AdjustWeight (fade, weight, speed) on you, others, zombies.")
		a("-- Queries: the game's raycasts / overlap checks (which script, its arguments, what it found) - how hits are found.")
		a("return {")
		a("\tPoses = {")
		for name, R in pairs(E.pose or {}) do
			a("\t\t[" .. qs(name) .. "] = {")
			for _, r in rows(R.rows) do a("\t\t\t" .. r .. ",") end
			a("\t\t},")
		end
		a("\t},")
		a("\tAmmo = {")
		for _, r in rows(E.oppAmmo or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tTraffic = {")
		for _, r in rows(E.oppTraffic or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tThirdPersonSounds = " .. cnt(E.oppSounds or {}) .. ",")
		a("\tAnimationCallCounts = " .. cnt(E.callN or {}) .. ",")
		a("\tAnimationCalls = { -- { At, whose, call, animation, arguments (fade, weight, speed / speed) }")
		for _, r in rows(E.calls or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tQueryScripts = " .. cnt(E.qScripts or {}) .. ",")
		a("\tQueries = { -- { At, script, method, arguments, result }")
		for _, r in rows(E.queries or {}) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end

	-------------------------------------------------------------------------------------------------- (3.39) zombies on buildings
	-- (5 a second: every zombie inside / on each placed building's box (+2 studs): when it got on, its state and speed there,
	--  the damage it took while there (spikes...), whether it died there, when it got off)
	function U.buildBox(B)
		local b = B.model
		if not (b and b.Parent) then return nil end
		if not B.box or now() - (B.boxAt or 0) > 2 then
			local ok, cf, size = pcall(function()
				if b:IsA("Model") then return b:GetBoundingBox() end
				return b.CFrame, b.Size
			end)
			if ok then B.box, B.size, B.boxAt = cf, size, now() end
		end
		return B.box, B.size
	end
	function U.buildTick()
		for _, B in E.buildOrder or {} do
			if not B.gone and B.model and B.model.Parent then
				local cf, size = U.buildBox(B)
				if cf then
					B.inside = B.inside or {}
					local half = size / 2 + Vector3.new(2, 3, 2)
					for agent, A in pairs(S.agents) do
						if A.root and not A.dead then
							local r = cf:PointToObjectSpace(A.root.Position)
							local inside = math.abs(r.X) <= half.X and math.abs(r.Y) <= half.Y and math.abs(r.Z) <= half.Z
							local I = B.inside[agent]
							local spd = rd((A.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude, 1)
							if inside and not I then
								I = { at = now(), hp = A.hp, states = {}, speeds = {} }
								B.inside[agent] = I
								A.inBuild = B
								B.zN = (B.zN or 0) + 1
								B.zKinds = B.zKinds or {}
								U.inc(B.zKinds, A.kind)
								cap(B.ev, { T(), A.kind .. "#" .. A.id .. " on it", A.state .. " · speed " .. fn(spd, 1) .. " · hp " .. fn(A.hp, 0) .. " · at " .. U.v3(r) }, 200)
							elseif inside and I then
								U.inc(I.states, A.state)
								cap(I.speeds, spd, 60)
							elseif not inside and I then
								B.inside[agent] = nil
								if A.inBuild == B then A.inBuild = nil end
								cap(B.ev, { T(), A.kind .. "#" .. A.id .. " off after " .. fn(now() - I.at, 2) .. "s", "hp " .. fn(I.hp, 0) .. "→" .. fn(A.hp, 0) .. " · states " .. cnt(I.states) .. " · speed " .. U.stat(I.speeds) }, 200)
								B.zStats = B.zStats or { time = {}, dmg = {} }
								cap(B.zStats.time, rd(now() - I.at, 2), 300)
								cap(B.zStats.dmg, rd(I.hp - A.hp, 1), 300)
							end
						end
					end
					for agent, I in pairs(B.inside) do
						local A = S.agents[agent]
						if not A or A.dead then
							B.inside[agent] = nil
							B.zDied = (B.zDied or 0) + 1
							cap(B.ev, { T(), "a zombie died on it after " .. fn(now() - I.at, 2) .. "s", "states " .. cnt(I.states) }, 200)
						end
					end
				end
			end
		end
	end
	-- (a zombie on a building: its damage there, its state changes there)
	function U.buildDmg(A, diff)
		local B = A.inBuild
		if not B then return end
		B.zDmg = (B.zDmg or 0) + diff
		cap(B.ev, { T(), A.kind .. "#" .. A.id .. " −" .. fn(diff, 1) .. " on it", A.state .. " · hp " .. fn(A.hp, 0) .. (U.lastHitter(A.agent) and " · (a player's hit)" or " · (no player's hit within 1.5s)") }, 200)
	end
	function U.buildState(A, was, v)
		local B = A.inBuild
		if B then cap(B.ev, { T(), A.kind .. "#" .. A.id .. " " .. was .. " → " .. v .. " on it" }, 200) end
		-- (and a zombie near any building - within 6 studs of its box - changing state: blocked, climbing, attacking it...)
		if not B and A.root then
			for _, B2 in E.buildOrder or {} do
				if not B2.gone then
					local cf, size = U.buildBox(B2)
					if cf then
						local r = cf:PointToObjectSpace(A.root.Position)
						local h = size / 2 + Vector3.new(6, 4, 6)
						if math.abs(r.X) <= h.X and math.abs(r.Y) <= h.Y and math.abs(r.Z) <= h.Z then
							cap(B2.ev, { T(), A.kind .. "#" .. A.id .. " " .. was .. " → " .. v .. " beside it", "at " .. U.v3(r) }, 200)
							break
						end
					end
				end
			end
		end
	end

	function U.zombieTemplates(Wd)
		Wd.zombieTemplates = {}
		local zr = game:GetService("ReplicatedFirst"):FindFirstChild("ZombieReplication")
		if not zr then return end
		for _, d in zr:GetDescendants() do
			if #Wd.zombieTemplates >= 60 then break end
			X.check()
			-- (every model a kind keeps - its body m_Zombie / m_Zombie_old, props like the keg, the torch, weapons - and its outfits)
			if (d:IsA("Model") and not (d.Parent and d.Parent:IsA("Model"))) or (d:IsA("Folder") and d.Name == "Outfits") or (d:IsA("BasePart") and d.Parent and d.Parent:IsA("Folder")) then
				Wd.zombieTemplates[#Wd.zombieTemplates + 1] = { path = sp(d, 5), class = d.ClassName, tree = U.snapOf(d, 2500) }
			end
		end
	end

	-------------------------------------------------------------------------------------------------- (3.40) every zombie look, for real
	-- (3.39 queued each look's snapshot as a background job 1.5s in; most bodies were culled or gone by then and came out
	--  empty. Now: wait until the body is built - 20+ parts - then take it at once, and take it again later if a bigger one of
	--  the same look turns up. Up to 10 looks a kind.)
	function U.variant(m, agent, Z)
		local at = agent and agent:GetAttributes() or {}
		local keyParts = {}
		for _, k in { "Outfit", "Shirt", "Pants", "Hat", "Nation", "Wound", "IsBoxer", "IsVampire", "Crawler", "Headless" } do
			if at[k] ~= nil then keyParts[#keyParts + 1] = k .. "=" .. tostring(at[k]) end
		end
		local key = table.concat(keyParts, " ")
		Z.variants = Z.variants or {}
		Z.variantKeys = Z.variantKeys or {}
		local V = Z.variantKeys[key]
		if type(V) ~= "table" then V = nil end
		if V and (V.n or 0) >= 40 then return end
		if not V then
			if #Z.variants >= 10 then return end
			V = { key = key, attrs = at, n = 0 }
			Z.variants[#Z.variants + 1] = V
			Z.variantKeys[key] = V
		end
		if V.busy then return end
		V.busy = true
		task.spawn(function()
			local t0 = os.clock()
			while m.Parent and os.clock() - t0 < 25 do
				if #m:GetDescendants() >= 20 then
					task.wait(0.6) -- (let it finish dressing)
					if not m.Parent then break end
					local n = #m:GetDescendants()
					if n > (V.n or 0) then
						local tree = U.snapOf(m, 3000)
						if tree then V.tree, V.n, V.at, V.name = tree, n, T(), m.Name end
					end
					break
				end
				task.wait(0.5)
			end
			V.busy = false
		end)
	end

	-------------------------------------------------------------------------------------------------- (3.40) your HUD per weapon, your body
	-- (what the screen shows with each thing you hold - which phone action buttons Powder puts up and their icons, the fire
	--  button's picture, which in-game panels are on, where the hotbar and health bar sit in pixels - and your own body: the
	--  class uniform, body colours, accessories, what's visible of you in first person)
	local function absBox(g)
		local ok, r = pcall(function()
			return string.format("{%d,%d %dx%d}", g.AbsolutePosition.X, g.AbsolutePosition.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y)
		end)
		return ok and r or "?"
	end
	local function imgOf(g)
		local ok, r = pcall(function() return g.Image end)
		return ok and tostring(r) or nil
	end
	function U.hudSnap(why)
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		local o = { at = T(), why = why, tool = (function() local ch = me() local t = ch and ch:FindFirstChildOfClass("Tool") return t and t.Name end)() }
		local cam = workspace.CurrentCamera
		o.viewport = cam and string.format("%dx%d", cam.ViewportSize.X, cam.ViewportSize.Y) or "?"
		local mg = pg:FindFirstChild("MobileGui")
		local fb = mg and mg:FindFirstChild("FireButton")
		if fb then
			local il = fb:FindFirstChildOfClass("ImageLabel")
			o.fireButton = { box = absBox(fb), image = il and imgOf(il), visible = fb.Visible }
			local ls = fb:FindFirstChild("Listing")
			o.listing = {}
			if ls then
				for _, b in ls:GetChildren() do
					if b:IsA("GuiObject") and b.Visible then
						local ic = b:FindFirstChild("BtnIcon")
						o.listing[#o.listing + 1] = { name = b.Name, box = absBox(b), icon = ic and imgOf(ic) }
					end
				end
			end
			local sd = fb:FindFirstChild("SwingDirection")
			o.swingDirection = sd and sd.Visible
		end
		local tg = pg:FindFirstChild("TouchGui")
		local jb = tg and tg:FindFirstChild("JumpButton", true)
		o.robloxJump = jb and jb.Visible
		local ng = pg:FindFirstChild("NewUI")
		local alive = ng and ng:FindFirstChild("Alive", true)
		if alive then
			o.alive = {}
			for _, grp in { "Visuals", "Stats" } do
				local f = alive:FindFirstChild(grp)
				if f then
					for _, c in f:GetChildren() do
						if c:IsA("GuiObject") and c.Visible then o.alive[#o.alive + 1] = grp .. "." .. c.Name .. " " .. absBox(c) end
					end
				end
			end
			local hb = alive:FindFirstChild("HealthBar", true)
			o.healthBar = hb and absBox(hb)
		end
		local bp = pg:FindFirstChild("BackpackGui")
		local hot = bp and bp:FindFirstChild("Hotbar", true)
		if hot then
			local n = 0
			for _, c in hot:GetChildren() do if c:IsA("GuiButton") and c.Visible then n += 1 end end
			o.hotbar = absBox(hot) .. " slots " .. n
		end
		-- (first person: what of you and your weapon is drawn)
		local ch = me()
		if ch then
			local vis = {}
			for _, p in ch:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 1 and p.LocalTransparencyModifier < 0.98 and #vis < 30 then
					vis[#vis + 1] = p.Name .. (p.LocalTransparencyModifier > 0 and ("@" .. fn(p.LocalTransparencyModifier, 2)) or "")
				end
			end
			o.drawnOfYou = vis
		end
		E.hud = E.hud or {}
		local sig = tostring(o.tool) .. "|" .. table.concat((function() local t = {} for _, b in o.listing or {} do t[#t + 1] = b.name end return t end)(), ",")
		E.hudSeen = E.hudSeen or {}
		if E.hudSeen[sig] and why ~= "start" then return end
		E.hudSeen[sig] = true
		if #E.hud < 80 then E.hud[#E.hud + 1] = o end
	end
	function U.meSnap(ch)
		if not ch then return end
		local o = { at = T(), clothes = {}, accessories = {}, parts = {} }
		for _, c in ch:GetChildren() do
			if c:IsA("Shirt") then o.clothes[#o.clothes + 1] = "Shirt " .. tostring(c.ShirtTemplate)
			elseif c:IsA("Pants") then o.clothes[#o.clothes + 1] = "Pants " .. tostring(c.PantsTemplate)
			elseif c:IsA("ShirtGraphic") then o.clothes[#o.clothes + 1] = "ShirtGraphic " .. tostring(c.Graphic)
			elseif c:IsA("BodyColors") then
				o.bodyColors = string.format("head %s torso %s arms %s/%s legs %s/%s", tostring(c.HeadColor3), tostring(c.TorsoColor3),
					tostring(c.LeftArmColor3), tostring(c.RightArmColor3), tostring(c.LeftLegColor3), tostring(c.RightLegColor3))
			elseif c:IsA("Accessory") or c:IsA("Model") then
				local h = c:FindFirstChild("Handle") or c:FindFirstChildWhichIsA("BasePart", true)
				local mesh = h and (h:FindFirstChildOfClass("SpecialMesh") or (h:IsA("MeshPart") and h))
				local mid = mesh and (pcall(function() return mesh.MeshId end) and mesh.MeshId) or nil
				o.accessories[#o.accessories + 1] = c.ClassName .. " " .. c.Name .. (mid and (" mesh " .. tostring(mid)) or "")
			elseif c:IsA("BasePart") then
				o.parts[#o.parts + 1] = c.Name .. " " .. U.v3(c.Size) .. " " .. tostring(c.Color)
			end
		end
		local h = ch:FindFirstChildOfClass("Humanoid")
		if h then o.humanoid = string.format("walk %s jump %s hip %s rig %s", fn(h.WalkSpeed, 1), fn(h.JumpPower, 1), fn(h.HipHeight, 2), tostring(h.RigType)) end
		o.tree = U.snapOf(ch, 1500)
		E.me = E.me or {}
		if #E.me < 6 then E.me[#E.me + 1] = o end
	end
	function U.hudText(a)
		a("\tHudByTool = { -- (3.40) the screen with each thing you held: phone action buttons (name, {x,y wxh} px, icon), the fire button, in-game panels, hotbar, what of you is drawn")
		for _, o in E.hud or {} do
			a("\t\t{ At = " .. fn(o.at, 2) .. ", Why = " .. qs(o.why or "") .. ", Tool = " .. qs(o.tool or "(nothing)") .. ", Viewport = " .. qs(o.viewport) .. ",")
			a("\t\t\tFireButton = " .. deep(o.fireButton or {}, 2) .. ", SwingDirection = " .. tostring(o.swingDirection) .. ", RobloxJump = " .. tostring(o.robloxJump) .. ",")
			a("\t\t\tListing = " .. deep(o.listing or {}, 3) .. ",")
			a("\t\t\tAlive = " .. deep(o.alive or {}, 2) .. ", HealthBar = " .. qs(o.healthBar or "?") .. ", Hotbar = " .. qs(o.hotbar or "?") .. ",")
			a("\t\t\tDrawnOfYou = " .. deep(o.drawnOfYou or {}, 2) .. " },")
		end
		a("\t},")
		a("\tMyCharacter = { -- (3.40) your body as the game dressed it")
		for _, o in E.me or {} do
			a("\t\t{ At = " .. fn(o.at, 2) .. ", Clothes = " .. deep(o.clothes, 2) .. ", BodyColors = " .. qs(o.bodyColors or "?") .. ", Humanoid = " .. qs(o.humanoid or "?") .. ",")
			a("\t\t\tAccessories = " .. deep(o.accessories, 2) .. ", Parts = " .. deep(o.parts, 2) .. ", Tree = ")
			treeText(a, o.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
	end

	function S.mainText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "rounds + zombies")
		a("-- Zombies[kind]: Speed[state] = real ground speed (studs/s) while in that state, sampled 1 a second; StateTime = how long each")
		a("-- state lasted; Next = what followed what; Actions[state]: Range = how far the nearest player was when it began, Windup = from it")
		a("-- beginning to a player losing health, Damage, Missed = ended without a hit, Victims; Life = seconds from spawn to death;")
		a("-- KilledBy / KilledWith = the last shot / swing / gib on it within 1.5s; AnimsByState = which animation its drawn model played")
		a("-- in each state (named from ZombieReplication's folders); Visual = the model drawn for it (builder); Agent = the server's agent.")
		a(X.TREEHEADER)
		a("return {")
		a("\tGame = \"Powder\", Started = " .. qs(S.when or "?") .. ", Duration = " .. fn(now() - (S.t0 or now()), 1) .. ", ZombiesSeen = " .. (S.zSeen or 0) .. ",")
		a("\tRounds = {")
		for _, R in S.roundList do
			local gaps = {}
			for i = 2, #R.spawnTimes do gaps[#gaps + 1] = R.spawnTimes[i] - R.spawnTimes[i - 1] end
			a(string.format("\t\t{ Round = %s, From = %s, To = %s, Spawns = %d, Kinds = %s, SpawnGap = %s, Deaths = %d, MaxAlive = %d, PlayerDeaths = %d, DamageTaken = %s, SpawnTimes = %s },",
				ser(R.n), fn(R.from, 2), R.to and fn(R.to, 2) or "nil", R.spawns, cnt(R.kinds), U.stat(gaps), R.deaths, R.maxAlive, R.playerDeaths, fn(R.damageTaken, 1), deep(R.spawnTimes, 3)))
		end
		a("\t},")
		a("\tStateChanges = { -- every GameStates value, workspace attribute, round sound: { At, what, value }")
		for _, r in rows(S.rounds) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tAlive = { -- { At, zombies alive, players alive } each second")
		local al = {}
		for _, e in S.alive do al[#al + 1] = string.format("{%s,%d,%d}", fn(e[1], 0), e[2], e[3]) if #al % 20 == 0 then a("\t\t" .. table.concat(al, ", ") .. ",") table.clear(al) end end
		if #al > 0 then a("\t\t" .. table.concat(al, ", ") .. ",") end
		a("\t},")
		a("\tZombies = {")
		for _, kind in S.zorder do
			local Z = S.ztypes[kind]
			a("\t\t[" .. qs(kind) .. "] = {")
			a("\t\t\tSeen = " .. Z.seen .. ", Drawn = " .. (Z.visualN or 0) .. ", Deaths = " .. Z.deaths .. ", Life = " .. U.stat(Z.life) .. ",")
			a("\t\t\tHumanoid = " .. deep(Z.hum or {}, 4) .. ",")
			a("\t\t\tMaxHealth = " .. U.stat(Z.hp) .. ", WalkSpeed = " .. U.stat(Z.ws) .. ", DamageTaken = " .. U.stat(Z.hits) .. ", SpawnDistance = " .. U.stat(Z.spawnDist) .. ",")
			a("\t\t\tSpeed = {")
			for st, l in pairs(Z.speed) do a("\t\t\t\t[" .. qs(st) .. "] = " .. U.stat(l) .. ",") end
			a("\t\t\t},")
			a("\t\t\tStateTime = {")
			for st, l in pairs(Z.stateDur) do a("\t\t\t\t[" .. qs(st) .. "] = " .. U.stat(l) .. ",") end
			a("\t\t\t},")
			a("\t\t\tStates = " .. cnt(Z.stateN) .. ",")
			a("\t\t\tNext = " .. cnt(Z.trans) .. ",")
			a("\t\t\tActions = {")
			for st, act in pairs(Z.actions) do
				a(string.format("\t\t\t\t[%s] = { N = %d, Range = %s, Windup = %s, Damage = %s, Duration = %s, Missed = %d, Victims = %s },", qs(st), act.n, U.stat(act.range),
					U.stat(act.windup), U.stat(act.dmg), U.stat(act.dur), act.missed, cnt(act.victims)))
			end
			a("\t\t\t},")
			a("\t\t\tKilledBy = " .. cnt(Z.killedBy) .. ", KilledWith = " .. cnt(Z.killedWith) .. ",")
			a("\t\t\tAttributes = " .. cnt(Z.attrs) .. ",")
			a("\t\t\tAnimsByState = {")
			for st, l in pairs(Z.anims) do a("\t\t\t\t[" .. qs(st) .. "] = " .. cnt(l) .. ",") end
			a("\t\t\t},")
			a("\t\t\tAnimLengths = " .. deep(Z.animLens or {}, 4) .. ",")
			a("\t\t\tSounds = " .. cnt(Z.sounds) .. ",")
			a("\t\t\tAgent = ")
			treeText(a, Z.agentTree, "\t\t\t")
			a("\t\t\t, VisualName = " .. qs(Z.visualName or "?") .. ", Visual = ")
			treeText(a, Z.visual, "\t\t\t")
			a("\t\t\t, Variants = { -- (each different look: its agent's attributes, its drawn body when fully built)")
			for _, V in Z.variants or {} do
				a("\t\t\t\t{ Key = " .. qs(V.key) .. ", Parts = " .. tostring(V.n) .. ", Attributes = " .. deep(V.attrs or {}, 3) .. ", Tree = ")
				treeText(a, V.tree, "\t\t\t\t\t")
				a("\t\t\t\t},")
			end
			a("\t\t\t}")
			a("\t\t},")
		end
		a("\t},")
		a("\tDamageNotFromAnAction = { -- { At, player, amount, nearest zombie kind, its distance, its state }")
		for _, r in rows(S.otherDamage) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tEachZombie = { -- every zombie's own timeline: { At, kind, text, extra }")
		for _, A in S.zlog do
			a(string.format("\t\t{ Id = %d, Kind = %s, Born = %s, Died = %s, Spawn = %s, Events = {", A.id, qs(A.kind), fn(A.bornT, 2), A.diedT and fn(A.diedT, 2) or "nil", U.v3(A.spawn)))
			for _, r in rows(A.ev) do a("\t\t\t" .. r .. ",") end
			a("\t\t} },")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.playersText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "players")
		a("-- Shots: { At, length, hit?, tool, opts } (from the server's tracers: hit = not Miss); Anims: { At, id, name, speed, tool };")
		a("-- Tools: equip / unequip / grip (HandleWeld) on-off; Health: { At, change, health, what did it }; Positions: { At, x, y, z, speed, hp, tool }")
		a("return {")
		for _, R in S.plOrder do
			a("\t[" .. qs(R.name) .. "] = {")
			a("\t\tUserId = " .. R.userId .. ", You = " .. tostring(R.name == LP.Name) .. ", Joined = " .. fn(R.joined, 2) .. ", Spawns = " .. R.spawns .. ", Deaths = " .. R.deaths .. ",")
			a("\t\tAttributes = " .. deep(R.attrs or {}, 3) .. ",")
			a("\t\tCharacterAttributes = " .. deep(R.charAttrs or {}, 3) .. ", Tags = " .. deep(R.tags or {}, 3) .. ",")
			a("\t\tStats = " .. deep(R.stats or {}, 3) .. ",")
			a("\t\tAnimationCounts = " .. cnt(R.animN) .. ",")
			a("\t\tSounds = " .. cnt(R.sounds) .. ", Particles = " .. cnt(R.particles) .. ",")
			for _, k in { { "Events", R.ev }, { "Tools", R.tools }, { "Shots", R.shots }, { "Gibs", R.gibs }, { "Health", R.hp }, { "Anims", R.anims }, { "Positions", R.pos } } do
				a("\t\t" .. k[1] .. " = {")
				for _, r in rows(k[2]) do a("\t\t\t" .. r .. ",") end
				a("\t\t},")
			end
			a("\t},")
		end
		a("\t[\"(shots nobody was near)\"] = {")
		for _, r in rows(S.strayShots) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.weaponsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "weapons")
		a("-- Tools[name]: Config = its Configuration's attributes; Grip = its HandleWeld; Traffic = what you sent on its remotes (⇢) and what came")
		a("-- back (⇠); Ammo = ShotsLoaded / ReloadStage / attributes over time; Tree / Model = builders. YourShots: { At, from, to, length, hit?,")
		a("-- spread (° from where the camera looked), tool, since you sent Fire }. YourAnims: markers = { name, time in the animation, param }.")
		a("-- Motion (20/s while holding a tool, only changes): cam = camera from your head, weapon = its Handle from the camera, fov.")
		a(X.TREEHEADER)
		a("return {")
		a("\tTools = {")
		for _, k in S.toolOrder do
			local W = S.tools[k]
			a("\t\t[" .. qs(k) .. "] = {")
			a("\t\t\tFirstSeen = " .. fn(W.at, 2) .. ", Owner = " .. qs(W.owner or "?") .. ", Yours = " .. tostring(W.mine) .. ",")
			a("\t\t\tAttributes = " .. deep(W.attrs or {}, 4) .. ", Tags = " .. deep(W.tags or {}, 4) .. ",")
			a("\t\t\tConfig = " .. deep(W.config or {}, 4) .. ",")
			a("\t\t\tGrip = " .. deep(W.grip or {}, 4) .. ",")
			a("\t\t\tChildren = " .. deep(W.children or {}, 4) .. ",")
			a("\t\t\tAnimations = " .. deep(W.anims or {}, 4) .. ",")
			a("\t\t\tAmmo = {")
			for _, r in rows(W.ammo or {}) do a("\t\t\t\t" .. r .. ",") end
			a("\t\t\t},")
			a("\t\t\tTraffic = {")
			for _, r in rows(W.traffic or {}) do a("\t\t\t\t" .. r .. ",") end
			a("\t\t\t},")
			a("\t\t\tTree = ")
			treeText(a, W.tree, "\t\t\t")
			a("\t\t\t, Model = ")
			treeText(a, W.model, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tYourShots = {")
		for _, r in rows(S.myShots) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("\tYourAnims = {")
		for _, e in S.myAnims do
			a(string.format("\t\t{ At = %s, Id = %s, Name = %s, Speed = %s, Length = %s, Looped = %s, Priority = %q, Tool = %s, Stopped = %s, Markers = %s },", fn(e.t, 3), qs(e.id or "?"),
				qs(e.name or ""), fn(e.speed, 3), fn(e.length, 3), tostring(e.looped), e.prio, qs(e.tool or ""), e.stopped and fn(e.stopped, 3) or "nil", deep(e.marks, 4)))
		end
		a("\t},")
		a("\tMotion = {")
		for _, r in rows(S.motion) do a("\t\t" .. r .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.worldText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "world")
		local Wd = S.world or {}
		a(X.TREEHEADER)
		a("return {")
		a("\tWorldReadAt = " .. (S.worldDone and fn(S.worldDone, 2) or "nil") .. ",")
		a("\tGameStates = " .. deep(Wd.gameStates or {}, 2) .. ",")
		a("\tWorkspaceAttributes = " .. deep(Wd.wsAttrs or {}, 2) .. ",")
		a("\tLighting = " .. deep(Wd.lighting or {}, 2) .. ",")
		a("\tLightingChildren = {")
		for _, o in Wd.lightKids or {} do
			a("\t\t{ " .. qs(o[1]) .. ", " .. qs(o[2]) .. ", ")
			treeText(a, o[3], "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tPlayerAttributes = " .. deep(Wd.playerAttrs or {}, 2) .. ",")
		a("\tYourFolders = " .. deep(Wd.folders or {}, 2) .. ",")
		a("\tMap = " .. deep(Wd.map or {}, 2) .. ",")
		a("\tPoints = " .. deep(Wd.points or {}, 2) .. ",")
		a("\tRemotes = " .. deep(Wd.remotes or {}, 2) .. ",")
		a("\tConfigurations = {")
		for _, c in Wd.configs or {} do
			a("\t\t{ Path = " .. qs(c.path) .. ", Attributes = " .. deep(c.attrs, 3) .. ", Values = " .. deep(c.values, 3) .. ", ParentAttributes = " .. deep(c.parentAttrs or {}, 3) .. " },")
		end
		a("\t},")
		a("\tZombieAssets = " .. deep(Wd.zombieAssets or {}, 2) .. ",")
		a("\tZombieTemplates = { -- (the client's own: each kind's body / props / outfits in ReplicatedFirst.ZombieReplication)")
		for _, z in Wd.zombieTemplates or {} do
			a("\t\t{ Path = " .. qs(z.path) .. ", Class = " .. qs(z.class) .. ", Tree = ")
			treeText(a, z.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tAnimationNames = " .. deep(S.animNames or {}, 2) .. ",")
		a("\tModules = {")
		for _, m in Wd.modules or {} do
			X.breathe()
			a("\t\t{ Path = " .. qs(m.path) .. ", Value = " .. (m.ok and deep(m.value, 3) or qs("couldn't require: " .. tostring(m.value))) .. " },")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.eventsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "events")
		a("-- { At, direction (⇠ server → you, ⇢ you → server, ↩ the server's answer), remote, arguments }")
		a("return {")
		for _, r in rows(S.events) do a("\t" .. r .. ",") end
		a("}")
		return table.concat(L, "\n")
	end
	function S.save(final)
		if not S.t0 or typeof(writefile) ~= "function" then return end
		if S.saving then return end
		S.saving = true
		local okAll, eAll = pcall(function()
			local note = {}
			local main
			for _, f in { { "MoveLogger_powder.txt", S.mainText }, { "MoveLogger_powder_players.txt", S.playersText }, { "MoveLogger_powder_weapons.txt", S.weaponsText },
				{ "MoveLogger_powder_world.txt", S.worldText }, { "MoveLogger_powder_events.txt", S.eventsText },
				{ "MoveLogger_powder_view.txt", S.viewText }, { "MoveLogger_powder_fx.txt", S.fxText }, { "MoveLogger_powder_build.txt", S.buildText },
				{ "MoveLogger_powder_grabs.txt", S.grabsText }, { "MoveLogger_powder_others.txt", S.othersText } } do
				local ok, txt = X.build(f[2])
				if ok and txt then
					local okW, eW = pcall(writefile, f[1], txt)
					if not okW then note[#note + 1] = f[1] .. ": " .. tostring(eW) end
					if f[1] == "MoveLogger_powder.txt" then main = txt end
				else
					note[#note + 1] = f[1] .. ": " .. tostring(txt)
					pcall(writefile, (string.gsub(f[1], "%.txt$", "_error.txt")), "-- the write-up failed at " .. fn(T(), 1) .. "s: " .. tostring(txt))
				end
			end
			-- (the UI: the recorder's own write-up)
			local Ur = X.ui
			local r = S.uiRec
			if not r and Ur and Ur.on then
				r = { index = 0, name = "Powder session UI (so far)", when = os.date("%Y-%m-%d %H:%M:%S"), duration = os.clock() - Ur.t0, events = Ur.ev, popups = Ur.popups,
					viewports = Ur.viewports, anims = Ur.anims, changes = Ur.nchg, placeId = game.PlaceId, game = GAME.name }
			end
			if r and X.Out and X.Out.ui then
				local ok2, t2 = X.build(X.Out.ui, r)
				if ok2 and t2 then
					-- (and the HUD as it was at the start, as builders)
					local hl = { t2, "", "-- the HUD at the session start (builders)", "return {" }
					for _, h in S.hud or {} do
						hl[#hl + 1] = "\t{ Name = " .. qs(h.name) .. ", Class = " .. qs(h.class) .. ", Enabled = " .. tostring(h.enabled) .. ", Tree = "
						local sub = {}
						treeText(function(s) sub[#sub + 1] = s end, h.tree, "\t\t")
						hl[#hl + 1] = table.concat(sub, "\n") .. " },"
					end
					hl[#hl + 1] = "}"
					local okW, eW = pcall(writefile, "MoveLogger_powder_ui.txt", table.concat(hl, "\n"))
					if not okW then note[#note + 1] = "ui: " .. tostring(eW) end
				else
					note[#note + 1] = "ui: " .. tostring(t2)
				end
			end
			cap(S.saves, { T(), #note == 0 and "ok" or table.concat(note, " · ") }, 200)
			if #note > 0 and toast then toast("Powder session save problem: " .. string.sub(table.concat(note, " · "), 1, 140)) end
			if final then
				if main and copyText then pcall(copyText, main, "Powder session") end
				if toast then toast("Powder session saved → MoveLogger_powder / _players / _weapons / _world / _events / _ui / _view / _fx / _build / _grabs / _others .txt") end
			end
		end)
		S.saving = false
		if not okAll and toast then toast("Powder session save failed: " .. string.sub(tostring(eAll), 1, 120)) end
	end
end


-- FIGHTING-GAME SESSION (3.41) -----------------------------------------------------------------------------------------
-- Log while you play a melee fighting game (Record tab → "Session"; Dueling and CombatW get their own adapters, any other
-- game the generic one). Saved every 60s and when it stops (executor writefile), as MoveLogger_<game>_*.txt:
--   <game>.txt         the fight: every action (an Action-priority animation) by you and everyone near - when, its
--                      animation (name, id, length, speed, its markers), what you pressed and sent just before it, the
--                      hits it landed (who, when after its start, how much), what it ran into (a block / parry / guard
--                      break / stagger on either side), when the next one started (the real swing delay); per weapon
--                      and per animation the averages of all of it; parries / clashes / criticals / ultimates /
--                      finishers / guard breaks found by name in attributes, values, remotes and animations
--   <game>_chars.txt   every fighter's own timeline: attributes and value objects changing (stun / posture / parry
--                      windows / ult charge...), health, humanoid states, tools, every animation start / stop
--   <game>_events.txt  every remote the server sent and you sent, by name (CombatW's nameless remotes named from its
--                      Network module), args in full, in order; counts per remote
--   <game>_data.txt    the game's own data modules (weapons, attacks, timings, hitboxes, criticals, ultimates, camera
--                      shake presets...) as the game loaded them - require()d and written out in full
--   <game>_view.txt    the camera: every shake (the game's shake module's calls with their numbers, and the camera's
--                      own jitter), every cutscene (the camera made Scriptable: its whole path at 60/s, FOV, relative to
--                      you), FOV / camera type / subject changes, lighting and post effects changing
--   <game>_fx.txt      every effect that appeared (particles / beams / trails / meshes: builders of the first few of
--                      each), every :Emit, every sound played
--   <game>_ui.txt      the UI recorder for all of it (every popup as a builder with its pixel layout, changes, tweens,
--                      presses) and the whole HUD at the start
X.FGS = { on = false }
Self.fgsRestore = function() if X.FGS.on then X.FGS.stop() end end
do
	local S = X.FGS
	local U = {}
	S.U = U -- (3.43: the Examination session names remotes with it)
	local function T() return rd(now() - (S.t0 or now()), 3) end
	local function cap(list, x, n) if #list < n then list[#list + 1] = x return true end return false end
	local function conn(sig, f) local c = sig:Connect(f) S.conns[#S.conns + 1] = c return c end
	local function deep(v, d) return X.NBS.deep(v, d) end
	local function inc(t, k, n) t[k] = (t[k] or 0) + (n or 1) end
	local function v3(v) return typeof(v) == "Vector3" and string.format("{%s,%s,%s}", fn(v.X, 2), fn(v.Y, 2), fn(v.Z, 2)) or "nil" end
	local function cfs(cf)
		if typeof(cf) ~= "CFrame" then return "nil" end
		local rx, ry, rz = cf:ToOrientation()
		return string.format("{%s,%s,%s | %s,%s,%s}", fn(cf.X, 3), fn(cf.Y, 3), fn(cf.Z, 3), fn(math.deg(rx), 1), fn(math.deg(ry), 1), fn(math.deg(rz), 1))
	end
	local function stat(list)
		if not list or #list == 0 then return "nil" end
		local mn, mx, sum = math.huge, -math.huge, 0
		for _, x in list do mn = math.min(mn, x) mx = math.max(mx, x) sum = sum + x end
		return string.format("{ Min = %s, Avg = %s, Max = %s, N = %d }", fn(mn, 3), fn(sum / #list, 3), fn(mx, 3), #list)
	end
	local function args(a, n, lim)
		local o = {}
		for i = 1, (n or a.n or #a) do o[i] = ser(a[i]) end
		return string.sub(table.concat(o, ", "), 1, lim or 900)
	end
	-- (words that mark the interesting moments, wherever they turn up: attribute / value / remote / animation names)
	S.KEYS = { "parry", "parried", "deflect", "block", "guard", "posture", "break", "stagger", "stun", "clash", "crit", "critical",
		"ult", "ultimate", "finish", "execut", "glory", "kill", "dodge", "dash", "counter", "riposte", "feint", "cancel", "combo",
		"cutscene", "cinematic", "shake", "ragdoll", "knock", "launch", "grab", "throw", "charge", "special", "awaken", "rage" }
	local function tagOf(s)
		s = string.lower(tostring(s or ""))
		for _, k in S.KEYS do if string.find(s, k, 1, true) then return k end end
		return nil
	end

	-------------------------------------------------------------------------------------------------- the game
	-- DU: Dueling (Remotes.PlayerCharacter.Request/Update, WeaponModulesShared, Actions, CinematicsController)
	-- CW: CombatW (Communication.Events with nameless remotes, Shared.Vendor.Network, Shared.Source.Weapon / GloryKill / Parry)
	function U.game()
		local rm = REP:FindFirstChild("Remotes")
		local pc = rm and rm:FindFirstChild("PlayerCharacter")
		if pc and pc:FindFirstChild("Request") and REP:FindFirstChild("WeaponModulesShared") then
			return { id = "DU", tag = "dueling", title = "Dueling",
				data = { "WeaponModulesShared", "Actions", "Modules.CameraShaker", "MiniBossKits", "Controllers.CombatController", "Controllers.CinematicsController",
					"GameManager.Globals", "WeaponCosmeticsShared", "Modules.BaseActionManager", "Controllers.CharacterController", "Modules.SpecialAnimation",
					"Modules.SerializeModule", "Controllers.TargetLockController", "Controllers.PlantedWeaponsController", "MapModules", "LightingPresets" } }
		end
		-- (3.44) TR: Trench (the SPH gun kit, BridgeNet, Modules.Combat.EnemyArmorConfig)
		if X.trMatch and X.trMatch() then
			return { id = "TR", tag = "trench", title = "Trench",
				data = { "SPH_Assets.GameConfig", "SPH_Assets.Mods", "Modules.Weapons.WeaponClass", "Modules.Weapons.WeaponTypes", "Modules.Weapons.MeleeClasses",
					"Modules.Weapons.PierceInfo", "Modules.Weapons.WeaponWeights", "Modules.Weapons.WeaponRarity", "Modules.Weapons.WeaponAffixConfig",
					"Modules.Weapons.AttachmentConfig", "Modules.Weapons.AmmoCategories", "Modules.Weapons.ArmorPierceRow", "Modules.Weapons.CharmConfig",
					"Modules.Weapons.WeaponMastery", "Modules.Combat.EnemyArmorConfig", "Modules.Combat.ArmorConfig", "Modules.Combat.AbilitySfx",
					"Modules.Combat.DodgeFX", "Modules.Journal.EnemySketchbookConfig", "Modules.Progression.MissionConfig",
					"Modules.WarAndDivisions.DefenceMissions", "Modules.WarAndDivisions.ModifierConfig", "Modules.WarAndDivisions.CaptureConfig",
					"Modules.Classes.ClassConfig", "Modules.Classes.ClassStatsConfig", "Modules.Classes.SkillTreeConfig", "Modules.Classes.ClassEffects",
					"TD1_SubclassFramework", "TD4_SubclassBalance", "CB_ClassBuffs", "TR_Config", "MO_MeleeEvents", "QE_HitSoundConfig" } }
		end
		-- (3.43) EX: Examination (Assets.Modules.Network - nameless remotes in Communication, Assets.Framework, workspace.Characters)
		if X.exMatch and X.exMatch(REP:FindFirstChild("Assets")) then
			return { id = "EX", tag = "exam", title = "Examination", net = "Assets.Modules.Network",
				data = { "Assets.Modules.MedkitConfig", "Assets.Modules.ControlBindingConfig", "Assets.Modules.CameraShaker", "Assets.Modules.QTEManager",
					"Assets.Modules.QTEService", "Assets.Modules.CharacterEffectSources", "Assets.Modules.CloakVisibility", "Assets.Modules.Infection.InfectionAssets",
					"Assets.Modules.Infection.InfectionCont", "Assets.Modules.MeleeFramework.MeleeClassCode", "Assets.Modules.MeleeFramework.Bayonet",
					"Assets.Modules.MeleeFramework.TheCoolViralFists", "Assets.Framework.Combat", "Assets.Framework.AmmoBox", "Assets.Framework.ClientOnlyGunTargets",
					"Assets.Framework.Infected.StunHandler", "Assets.Framework.Infected.StunHandlerGunner", "Assets.Framework.Infected.StunHandlerRIF",
					"Assets.Framework.Infected.DodgeRoll", "Assets.Framework.Infected.Sleep", "Assets.Framework.Interactions.DoorBashing",
					"LootCrateModule", "ElephantFootConfig", "afsBileConfig", "PostGameEventConfig", "CarryQuestConfig", "BTRAudioConfig",
					"Client.Controllers.DamageInputController" } }
		end
		local cm = REP:FindFirstChild("Communication")
		local sh = REP:FindFirstChild("Shared")
		if cm and cm:FindFirstChild("Events") and sh and sh:FindFirstChild("Source") and sh.Source:FindFirstChild("GloryKill") then
			return { id = "CW", tag = "combatw", title = "CombatW", net = "Shared.Vendor.Network",
				data = { "Shared.Source.Weapon", "Shared.Source.Skills", "Shared.Source.GloryKill", "Shared.Source.ParryShield", "Shared.Source.CameraShake",
					"Shared.Source.KillEffect", "Shared.Source.Character", "Shared.Source.State", "Shared.Source.Specs", "Shared.Assets.Items",
					"Client.Source.Parry", "Client.Source.Cutscenes.Metadata", "Client.Source.VFX.VFXClient.Configs" } }
		end
		return { id = "generic", tag = string.gsub(string.lower(GAME.name or "game"), "[^%w]", ""), title = tostring(GAME.name), data = {} }
	end
	function U.at(path)
		local x = REP
		for seg in string.gmatch(path, "[^%.]+") do
			x = x and x:FindFirstChild(seg)
		end
		return x
	end

	-------------------------------------------------------------------------------------------------- remote names
	-- (CombatW's client renames every remote to "" once its Network module has bound it: the names are got back from that
	--  module - its GetEventHandler / GetFunctionHandler's tables, or the handler behind each remote's connection)
	S.rname = setmetatable({}, { __mode = "k" })
	function U.nameOf(re)
		local n = S.rname[re]
		if n then return n end
		if re.Name ~= "" and re.Name ~= "Response" then return re.Name end
		if re.Name == "Response" and re.Parent then return (U.nameOf(re.Parent) or "?") .. ".Response" end
		return "<nameless " .. re.ClassName .. ">"
	end
	function U.cwNames()
		local mod = U.at(S.game and S.game.net or "Shared.Vendor.Network")
		if not mod then return 0 end
		local okR, Net = pcall(require, mod)
		if not okR or type(Net) ~= "table" then return 0 end
		local found = 0
		local gup = (debug and debug.getupvalues) or getupvalues
		local function fromTable(t)
			for k, h in pairs(t) do
				if type(k) == "string" and type(h) == "table" and typeof(rawget(h, "Remote")) == "Instance" then
					if not S.rname[h.Remote] then found = found + 1 end
					S.rname[h.Remote] = k
				end
			end
		end
		if type(gup) == "function" then
			local okE, env = pcall(getfenv, Net.FireServer)
			for _, nm in { "GetEventHandler", "GetFunctionHandler" } do
				local f = okE and type(env) == "table" and rawget(env, nm)
				if type(f) == "function" then
					local okU, ups = pcall(gup, f)
					if okU and type(ups) == "table" then
						for _, u in pairs(ups) do if type(u) == "table" then pcall(fromTable, u) end end
					end
				end
			end
		end
		-- (each nameless remote's own connection: the handler table it closes over has the name)
		if typeof(getconnections) == "function" and type(gup) == "function" then
			for _, re in REP.Communication:GetDescendants() do
				if (re:IsA("RemoteEvent") or re:IsA("UnreliableRemoteEvent")) and not S.rname[re] then
					local okC, cs = pcall(getconnections, re.OnClientEvent)
					for _, c in (okC and cs or {}) do
						local f = c.Function
						local okU, ups = pcall(gup, f)
						if okU and type(ups) == "table" then
							for _, u in pairs(ups) do
								if type(u) == "table" and type(rawget(u, "Name")) == "string" and rawget(u, "Remote") == re then
									S.rname[re] = u.Name
									found = found + 1
								end
							end
						end
					end
				end
			end
		end
		-- (and what you send, by the name the game uses)
		for _, m in { "FireServer", "InvokeServer", "InvokeServerWithTimeout" } do
			local orig = rawget(Net, m)
			if type(orig) == "function" then
				local wrapped = function(self, name, ...)
					if S.on then pcall(U.sent, tostring(name), table.pack(...), m) end
					return orig(self, name, ...)
				end
				Net[m] = wrapped
				local prev = Self.fgsNetRestore
				Self.fgsNetRestore = function() if prev then pcall(prev) end if Net[m] == wrapped then Net[m] = orig end end
				S.netWrapped = true
			end
		end
		return found
	end

	-------------------------------------------------------------------------------------------------- events
	function U.recv(re, a)
		if not S.on then return end
		local nm = U.nameOf(re)
		inc(S.inCount, nm)
		if S.game.id == "DU" and X.DUS and X.DUS.NOISY and X.DUS.NOISY[nm] then return end
		if S.game.id == "EX" and X.EXS and X.EXS.NOISY and X.EXS.NOISY[nm] then return end
		if S.game.id == "TR" and X.TRS and X.TRS.NOISY and X.TRS.NOISY[nm] then return end
		local row = { T(), "⇠", nm, args(a, a.n) }
		cap(S.events, row, 60000)
		local tg = tagOf(nm)
		if tg then cap(S.moments, { T(), "server", tg, nm, args(a, a.n, 300) }, 6000) end
		S.lastIn = { t = now(), name = nm }
		-- (what came in just after one of your actions started)
		local A = S.myAct
		if A and now() - A.t0 < 1.5 and #A.recv < 12 then A.recv[#A.recv + 1] = fn(now() - A.t0, 3) .. " " .. nm end
	end
	function U.sent(nm, a, how)
		if not S.on then return end
		inc(S.outCount, nm)
		if S.game.id == "DU" and X.DUS and X.DUS.NOISY and X.DUS.NOISY[nm] then return end
		if S.game.id == "EX" and X.EXS and X.EXS.NOISY and X.EXS.NOISY[nm] then return end
		if S.game.id == "TR" and X.TRS and X.TRS.NOISY and X.TRS.NOISY[nm] then return end
		cap(S.events, { T(), "⇢", nm, args(a, a.n), how }, 60000)
		local tg = tagOf(nm)
		if tg then cap(S.moments, { T(), "you sent", tg, nm, args(a, a.n, 300) }, 6000) end
		S.lastSent[#S.lastSent + 1] = { t = now(), name = nm }
		if #S.lastSent > 12 then table.remove(S.lastSent, 1) end
		local A = S.myAct
		if A and now() - A.t0 < 1.5 and #A.sentAfter < 12 then A.sentAfter[#A.sentAfter + 1] = fn(now() - A.t0, 3) .. " " .. nm end
	end
	function S.hk(kind, inst, a3, a4, a5)
		if kind == "Out" and typeof(inst) == "Instance" then
			if not (S.netWrapped and S.game.net) then pcall(U.sent, U.nameOf(inst), a3, a4) end
		elseif kind == "Emit" and typeof(inst) == "Instance" then
			local root = inst.Parent and (inst.Parent:FindFirstAncestorOfClass("Model") or inst.Parent) or inst
			local k = root.Name .. "/" .. inst.Name
			inc(S.emits, k, tonumber(a3) or 1)
		elseif kind == "Create" and typeof(inst) == "Instance" and not inst:IsDescendantOf(PG) then
			-- (world tweens: camera / lighting / effects)
			if inst:IsA("Camera") or inst:IsDescendantOf(game:GetService("Lighting")) or inst:IsA("PostEffect") then
				local gl = {}
				if type(a4) == "table" then for k, v in pairs(a4) do gl[#gl + 1] = tostring(k) .. "=" .. (X.lit(v) or ser(v)) end end
				cap(S.view, { T(), "tween", sp(inst, 4), typeof(a3) == "TweenInfo" and (fn(a3.Time, 3) .. "s " .. a3.EasingStyle.Name .. " " .. a3.EasingDirection.Name) or "?", table.concat(gl, ", ") }, 40000)
			end
		end
	end
	function U.hookRemotes(root)
		for _, re in root:GetDescendants() do
			if (re:IsA("RemoteEvent") or re:IsA("UnreliableRemoteEvent")) and not S.hooked[re] then
				S.hooked[re] = true
				conn(re.OnClientEvent, function(...) pcall(U.recv, re, table.pack(...)) end)
			end
			if re:IsA("RemoteEvent") or re:IsA("RemoteFunction") or re:IsA("UnreliableRemoteEvent") then
				GAME.outRemotes = GAME.outRemotes or {}
				GAME.outRemotes[re] = true
			end
		end
	end

	-------------------------------------------------------------------------------------------------- fighters
	function U.isFighter(m)
		return m and m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") ~= nil and m:FindFirstChild("HumanoidRootPart") ~= nil
	end
	function U.who(m)
		local pl = P:GetPlayerFromCharacter(m)
		return pl and (pl == LP and "you" or pl.Name) or ("npc:" .. m.Name)
	end
	function U.near(m)
		local me2 = me()
		local a = me2 and me2:FindFirstChild("HumanoidRootPart")
		local b = m:FindFirstChild("HumanoidRootPart")
		if not (a and b) then return math.huge end
		return (a.Position - b.Position).Magnitude
	end
	function U.animName(tr)
		local a = tr.Animation
		if not a then return "?" end
		local nm = a.Name
		local par = a.Parent
		if par and par ~= workspace and par.Name ~= "Animations" and nm ~= par.Name then nm = par.Name .. "." .. nm end
		if par and par.Parent and par.Name == "Animations" then nm = par.Parent.Name .. "." .. nm end
		return nm
	end
	function U.fighter(m)
		if S.fighters[m] or not U.isFighter(m) then return end
		local F = { m = m, who = U.who(m), conns = {}, log = {}, born = T() }
		S.fighters[m] = F
		S.fOrder[#S.fOrder + 1] = F
		local function fc(sig, f) F.conns[#F.conns + 1] = sig:Connect(f) end
		local function put(x) cap(F.log, x, 8000) end
		local h = m:FindFirstChildOfClass("Humanoid")
		local isMe = F.who == "you"
		put({ T(), "seen", "health " .. fn(h.Health, 1) .. "/" .. fn(h.MaxHealth, 1) .. " walk " .. fn(h.WalkSpeed, 1) .. " jump " .. fn(h.JumpPower, 1) })
		-- (attributes, on the model and its humanoid: stun / posture / parry windows / charge live here in most games)
		local function attrs(inst, pre)
			local a0 = inst:GetAttributes()
			if next(a0) then put({ T(), "attrs", pre, deep(a0, 2) }) end
			fc(inst.AttributeChanged, function(k)
				if not S.on then return end
				local v = inst:GetAttribute(k)
				put({ T(), "attr", pre .. k, ser(v) })
				local tg = tagOf(k)
				if tg and (isMe or U.near(m) < 60) then cap(S.moments, { T(), F.who, tg, pre .. k .. " = " .. ser(v), "" }, 6000) end
				if isMe and S.myAct and now() - S.myAct.t0 < 1.5 and #S.myAct.self < 12 then S.myAct.self[#S.myAct.self + 1] = fn(now() - S.myAct.t0, 3) .. " " .. k .. "=" .. ser(v) end
				pcall(U.onTargetState, F, k, v)
			end)
		end
		attrs(m, "")
		attrs(h, "Humanoid.")
		-- (value objects under it: states kept as BoolValues / StringValues...)
		local function valueObj(v)
			if not v:IsA("ValueBase") or v:IsA("ObjectValue") then return end
			local rel = sp(v, 3)
			fc(v.Changed, function(x)
				if not S.on then return end
				put({ T(), "value", rel, ser(x) })
				local tg = tagOf(v.Name)
				if tg and (isMe or U.near(m) < 60) then cap(S.moments, { T(), F.who, tg, v.Name .. " = " .. ser(x), "" }, 6000) end
				pcall(U.onTargetState, F, v.Name, x)
			end)
		end
		for _, d in m:GetDescendants() do pcall(valueObj, d) end
		fc(m.DescendantAdded, function(d)
			if not S.on then return end
			pcall(valueObj, d)
			if d:IsA("ValueBase") then put({ T(), "+value", d.Name .. " (" .. d.ClassName .. ") = " .. ser(d.Value) }) local tg = tagOf(d.Name) if tg then cap(S.moments, { T(), F.who, tg, "+" .. d.Name, "" }, 6000) end end
		end)
		-- (health: every change, with what landed it - the latest action of someone near)
		local last = h.Health
		fc(h.HealthChanged, function(hp)
			if not S.on then return end
			local d = last - hp
			last = hp
			if math.abs(d) < 0.01 then return end
			put({ T(), "health", fn(hp, 1), d > 0 and ("-" .. fn(d, 2)) or ("+" .. fn(-d, 2)) })
			if d > 0 then pcall(U.onHurt, F, d) end
		end)
		fc(h.StateChanged, function(_, new)
			if S.on then put({ T(), "state", new.Name }) end
		end)
		fc(m.ChildAdded, function(c) if S.on and c:IsA("Tool") then put({ T(), "equip", c.Name }) pcall(U.weapon, c, F) end end)
		fc(m.ChildRemoved, function(c) if S.on and c:IsA("Tool") then put({ T(), "unequip", c.Name }) end end)
		for _, c in m:GetChildren() do if c:IsA("Tool") then pcall(U.weapon, c, F) end end
		-- (animations: every start / stop; an Action one is an action)
		local an = h:FindFirstChildOfClass("Animator") or h:WaitForChild("Animator", 3)
		if an then
			fc(an.AnimationPlayed, function(tr) if S.on then pcall(U.anim, F, tr) end end)
		end
		fc(m.AncestryChanged, function(_, p) if p == nil and S.on then put({ T(), "gone", "" }) end end)
	end
	-- (the weapon a fighter holds: its model once, as a builder - parts' meshes and joints included)
	function U.weapon(t, F)
		local key = t.Name
		if S.weapons[key] then S.weapons[key].users[F.who] = true return end
		local W = { name = key, users = { [F.who] = true }, at = T(), attrs = t:GetAttributes() }
		S.weapons[key] = W
		S.wOrder[#S.wOrder + 1] = W
		X.job(function() W.tree = sf(X.snap, t, { n = C.TreeNodes - 2500 }) end)
	end

	-------------------------------------------------------------------------------------------------- actions
	function U.anim(F, tr)
		local a = tr.Animation
		local id = a and aid(a.AnimationId) or "?"
		local nm = U.animName(tr)
		fetch(id)
		local prio = tr.Priority.Name
		local act = (not tr.Looped) and tr.Priority.Value >= Enum.AnimationPriority.Action.Value
		local t0 = now()
		local R = { t = T(), id = id, name = nm, prio = prio, len = rd(tr.Length, 3), speed = rd(tr.Speed, 3), looped = tr.Looped }
		cap(F.log, { R.t, act and "ACTION" or "anim", nm .. " " .. id, prio .. (tr.Looped and " looped" or "") .. " len " .. fn(tr.Length, 3) .. " speed " .. fn(tr.Speed, 2) }, 8000)
		local tg = tagOf(nm)
		if tg and (F.who == "you" or U.near(F.m) < 60) then cap(S.moments, { R.t, F.who, tg, "▶ " .. nm, id }, 6000) end
		if not act then
			tr.Stopped:Once(function() if S.on then cap(F.log, { T(), "stop", nm, fn(now() - t0, 3) }, 8000) end end)
			return
		end
		-- (an action: what led to it, what it did)
		local A = { t0 = t0, at = R.t, who = F.who, id = id, name = nm, prio = prio, len = R.len, speed = R.speed, hits = {}, recv = {}, sentAfter = {}, self = {},
			tool = (function() local x = F.m:FindFirstChildOfClass("Tool") return x and x.Name end)(), against = {} }
		if F.who == "you" then
			-- (the presses just before it and what you sent)
			local ins = {}
			for i = #S.inputs, 1, -1 do
				local e = S.inputs[i]
				if t0 - e.t > 0.6 then break end
				table.insert(ins, 1, fn(t0 - e.t, 3) .. "s before: " .. e.what)
			end
			A.inputs = ins
			local snt = {}
			for _, e in S.lastSent do if t0 - e.t < 0.6 and t0 - e.t > -0.05 then snt[#snt + 1] = fn(t0 - e.t, 3) .. "s before: " .. e.name end end
			A.sentBefore = snt
			-- (the gap from your previous action: how soon the game let this one start)
			if S.myPrev then A.sincePrev = rd(t0 - S.myPrev.t0, 3) A.prevName = S.myPrev.name end
			S.myPrev = A
			S.myAct = A
		else
			if U.near(F.m) > 80 then return end
		end
		F.lastAct = A
		cap(S.actions, A, 20000)
		local st = S.byAnim[A.who == "you" and ("you · " .. nm) or ("others · " .. nm)]
		if not st then
			st = { name = nm, id = id, who = A.who == "you" and "you" or "others", n = 0, len = {}, speed = {}, firstHit = {}, dmg = {}, gap = {}, played = {}, tools = {}, prio = prio }
			S.byAnim[(A.who == "you" and "you · " or "others · ") .. nm] = st
		end
		st.n = st.n + 1
		st.len[#st.len + 1] = R.len
		st.speed[#st.speed + 1] = R.speed
		if A.tool then st.tools[A.tool] = true end
		if A.sincePrev and A.sincePrev < 3 then st.gap[#st.gap + 1] = A.sincePrev end
		A.st = st
		tr.Stopped:Once(function()
			A.played = rd(now() - t0, 3)
			st.played[#st.played + 1] = A.played
			local info = kfs[id]
			if type(info) == "table" and #info.markers > 0 then
				local mk = {}
				for _, x in info.markers do mk[#mk + 1] = x.name .. "@" .. fn(x.time, 3) end
				A.markers = table.concat(mk, " ")
				st.markers = A.markers
			end
		end)
	end
	-- (someone got hurt: put on the latest action of whoever is nearest to them that started within 1.5s)
	function U.onHurt(F, d)
		local best, bd = nil, math.huge
		for m, G in S.fighters do
			local A = G.lastAct
			if G ~= F and A and now() - A.t0 < 1.5 then
				local a = m:FindFirstChild("HumanoidRootPart")
				local b = F.m:FindFirstChild("HumanoidRootPart")
				local dist = (a and b) and (a.Position - b.Position).Magnitude or math.huge
				if dist < bd and dist < 30 then best, bd = A, dist end
			end
		end
		if best then
			local dt = rd(now() - best.t0, 3)
			if #best.hits < 10 then best.hits[#best.hits + 1] = { who = F.who, after = dt, dmg = rd(d, 2), dist = rd(bd, 1) } end
			if #best.hits == 1 and best.st then best.st.firstHit[#best.st.firstHit + 1] = dt end
			if best.st then best.st.dmg[#best.st.dmg + 1] = rd(d, 2) end
		end
	end
	-- (a fighter's state turning to block / parry / stun / guard break while someone's action is under way near them)
	function U.onTargetState(F, k, v)
		if not tagOf(k) then return end
		for m, G in S.fighters do
			local A = G.lastAct
			if G ~= F and A and now() - A.t0 < 1.5 and #A.against < 10 then
				A.against[#A.against + 1] = fn(now() - A.t0, 3) .. " " .. F.who .. " " .. k .. "=" .. ser(v)
			end
		end
	end

	-- (3.42) for the Dueling session: its Health attribute drops count as hits too
	S.onHurt = function(F, d) return U.onHurt(F, d) end

	-------------------------------------------------------------------------------------------------- the camera
	-- (every frame: what changed - type, subject, FOV, Humanoid.CameraOffset; a Scriptable stretch is a cutscene, kept
	--  whole at 60/s; shakes from the game's shake module's calls, and the camera's own jitter while you don't move it)
	function U.camStep(dt)
		local c = workspace.CurrentCamera
		if not c then return end
		local L = S.camL
		local ct = c.CameraType.Name
		local subj = c.CameraSubject and sp(c.CameraSubject, 3) or "nil"
		if ct ~= L.ct then
			cap(S.view, { T(), "cameraType", ct, L.ct or "-" }, 40000)
			if ct == "Scriptable" then
				S.cut = { at = T(), t0 = now(), path = {}, before = S.lastIn and S.lastIn.name or nil, fovs = {} }
			elseif L.ct == "Scriptable" and S.cut then
				S.cut.dur = rd(now() - S.cut.t0, 3)
				cap(S.cutscenes, S.cut, 200)
				S.cut = nil
			end
			L.ct = ct
		end
		if subj ~= L.subj then cap(S.view, { T(), "subject", subj }, 40000) L.subj = subj end
		local fov = rd(c.FieldOfView, 2)
		if fov ~= L.fov then cap(S.view, { T(), "fov", fov }, 40000) L.fov = fov end
		local ch = me()
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum then
			local off = v3(hum.CameraOffset)
			if off ~= L.off then cap(S.view, { T(), "cameraOffset", off }, 40000) L.off = off end
		end
		if S.cut then
			L.cacc = (L.cacc or 0) + dt
			if L.cacc >= 1 / 60 and #S.cut.path < 6000 then
				L.cacc = 0
				S.cut.path[#S.cut.path + 1] = { rd(now() - S.cut.t0, 3), cfs(c.CFrame), fov, root and cfs(root.CFrame:ToObjectSpace(c.CFrame)) or "nil" }
			end
		end
		-- (jitter: the camera turning more than the mouse / thumbstick asked - a shake the game does by moving the CFrame)
		local look = c.CFrame
		if L.cf and not S.cut and root then
			local rel = root.CFrame:ToObjectSpace(look)
			if L.rel then
				local d = (rel.Position - L.rel.Position).Magnitude
				local ang = math.deg(math.acos(math.clamp(rel.LookVector:Dot(L.rel.LookVector), -1, 1)))
				local input = (now() - (S.lastMouse or 0)) < 0.05
				if (d > 0.08 or (ang > 1.2 and not input)) and #S.jitter < 20000 then
					S.jitter[#S.jitter + 1] = { T(), rd(d, 3), rd(ang, 2) }
				end
			end
			L.rel = rel
		end
		L.cf = look
	end
	-- (the game's own camera shake modules: every call, with its numbers)
	function U.hookShakers()
		local n = 0
		for _, mod in REP:GetDescendants() do
			if mod:IsA("ModuleScript") and (mod.Name == "CameraShaker" or mod.Name == "EZCameraShake" or mod.Name == "CameraShakers" or mod.Name == "CameraShakePresets") then
				local ok, M = pcall(require, mod)
				if ok and type(M) == "table" then
					cap(S.data, { path = sp(mod, 5), text = deep(M, 1) }, 2000)
					for _, m in { "Shake", "ShakeOnce", "StartShake", "ShakeSustain" } do
						local orig = rawget(M, m)
						if type(orig) == "function" then
							local wrapped = function(self, ...)
								if S.on then
									local a = table.pack(...)
									cap(S.shakes, { T(), sp(mod, 3) .. ":" .. m, args(a, a.n, 400), S.lastIn and S.lastIn.name or "" }, 20000)
								end
								return orig(self, ...)
							end
							M[m] = wrapped
							n = n + 1
							local prev = Self.fgsShakeRestore
							Self.fgsShakeRestore = function() if prev then pcall(prev) end if M[m] == wrapped then M[m] = orig end end
						end
					end
					-- (CombatW keeps its shaker instance in CameraShakers.main)
					local inst = rawget(M, "main")
					if type(inst) == "table" then
						local mt = getmetatable(inst)
						local cls = mt and (type(mt.__index) == "table" and mt.__index or mt) or nil
						for _, m in { "Shake", "ShakeOnce", "StartShake", "ShakeSustain" } do
							local orig = cls and rawget(cls, m)
							if type(orig) == "function" and rawget(inst, m) == nil then
								inst[m] = function(self, ...)
									if S.on then
										local a = table.pack(...)
										cap(S.shakes, { T(), "CameraShakers.main:" .. m, args(a, a.n, 400), S.lastIn and S.lastIn.name or "" }, 20000)
									end
									return orig(self, ...)
								end
								n = n + 1
								local prev = Self.fgsShakeRestore
								Self.fgsShakeRestore = function() if prev then pcall(prev) end inst[m] = nil end
							end
						end
					end
				end
			end
		end
		return n
	end
	-- (lighting and post effects: every property change)
	function U.watchLighting()
		local Lg = game:GetService("Lighting")
		local function w(e)
			if not (e:IsA("PostEffect") or e:IsA("Atmosphere") or e:IsA("Sky")) or S.lseen[e] then return end
			S.lseen[e] = true
			conn(e.Changed, function(k)
				if not S.on or k == "Parent" or k == "Name" then return end
				cap(S.view, { T(), "effect", sp(e, 3) .. "." .. k, X.lit(gp(e, k)) or ser(gp(e, k)) }, 40000)
			end)
		end
		for _, e in Lg:GetDescendants() do w(e) end
		conn(Lg.DescendantAdded, function(e) if S.on then cap(S.view, { T(), "effect+", sp(e, 3), e.ClassName }, 40000) w(e) end end)
		local cam = workspace.CurrentCamera
		if cam then
			for _, e in cam:GetChildren() do w(e) end
			conn(cam.ChildAdded, function(e) if S.on then w(e) if e:IsA("PostEffect") then cap(S.view, { T(), "effect+", "Camera." .. e.Name, e.ClassName }, 40000) end end end)
		end
		for _, k in { "ClockTime", "Brightness", "ExposureCompensation", "Ambient", "OutdoorAmbient", "FogEnd", "FogColor" } do
			conn(Lg:GetPropertyChangedSignal(k), function() if S.on then cap(S.view, { T(), "lighting", k, X.lit(Lg[k]) or ser(Lg[k]) }, 40000) end end)
		end
	end

	-------------------------------------------------------------------------------------------------- effects and sounds
	S.FXC = { ParticleEmitter = true, Beam = true, Trail = true, Explosion = true, Fire = true, Smoke = true, Sparkles = true, Highlight = true }
	function U.fxRoot(d)
		local r = d
		while r.Parent and r.Parent ~= workspace and not U.isFighter(r.Parent) and r.Parent ~= workspace.CurrentCamera do r = r.Parent end
		return r
	end
	function U.fx(d)
		local r = U.fxRoot(d)
		if S.fxSeen[r] then return end
		S.fxSeen[r] = true
		local owner = r.Parent and U.isFighter(r.Parent) and U.who(r.Parent) or nil
		local key = r.Name .. (owner and (" on " .. (owner == "you" and "you" or "a fighter")) or "")
		local E = S.fx[key]
		if not E then
			E = { name = r.Name, class = r.ClassName, n = 0, first = T(), trees = {}, owners = {} }
			S.fx[key] = E
			S.fxOrder[#S.fxOrder + 1] = key
		end
		E.n = E.n + 1
		if owner then E.owners[owner] = true end
		if #E.trees < 2 and #S.fxOrder < 400 then
			task.delay(0.05, function()
				if r.Parent then X.job(function() if #E.trees < 2 then E.trees[#E.trees + 1] = { T(), sf(X.snap, r, { n = C.TreeNodes - 1200 }) } end end) end
			end)
		end
		cap(S.fxLog, { T(), key, owner or "", S.lastIn and S.lastIn.name or "" }, 30000)
	end
	function U.sound(s)
		if S.sseen[s] then return end
		S.sseen[s] = true
		local function played()
			if not S.on then return end
			local owner = nil
			local x = s.Parent
			while x and x ~= workspace do if U.isFighter(x) then owner = U.who(x) break end x = x.Parent end
			cap(S.sounds, { T(), s.Name, aid(s.SoundId) or tostring(s.SoundId), fn(s.Volume, 2), fn(s.PlaybackSpeed, 2), owner or sp(s.Parent, 3) }, 30000)
		end
		conn(s.Played, played)
		if s.IsPlaying then played() end
	end

	-------------------------------------------------------------------------------------------------- the game's data
	-- (every module under the game's data folders as it returns it - the loaded ones first: requiring one the game
	--  hasn't needed yet could start something, so only data-looking ones are required fresh)
	function U.dumpData()
		local loaded = {}
		if typeof(getloadedmodules) == "function" then
			local ok, l = pcall(getloadedmodules)
			if ok and type(l) == "table" then for _, m in l do loaded[m] = true end end
		end
		local total = 0
		for _, path in S.game.data do
			local root = U.at(path)
			if root then
				local list = root:IsA("ModuleScript") and { root } or {}
				for _, d in root:GetDescendants() do if d:IsA("ModuleScript") then list[#list + 1] = d end end
				if root:IsA("ModuleScript") then list = { root, table.unpack(list, 2) } end
				for _, mod in list do
					if total > 6000000 or #S.data >= 3000 then break end
					X.check()
					local nm = string.lower(mod.Name)
					local risky = string.find(nm, "controller") or string.find(nm, "handler") or string.find(nm, "service") or string.find(nm, "client") or string.find(nm, "runner")
					if loaded[mod] or not risky then
						local ok, v = pcall(require, mod)
						if ok then
							local okD, txt = pcall(deep, v, 1)
							if okD and txt then
								if #txt > 120000 then txt = string.sub(txt, 1, 120000) .. "\n-- … (cut at 120KB)" end
								total = total + #txt
								cap(S.data, { path = sp(mod, 8), text = txt }, 3000)
							end
						end
					end
				end
			end
		end
		-- (and every folder of Animations the game keeps: name → id, so every animation in the logs has a name)
		local n = 0
		for _, a in REP:GetDescendants() do
			if a:IsA("Animation") and n < 6000 then
				n = n + 1
				local id = aid(a.AnimationId)
				if id then S.animIndex[#S.animIndex + 1] = { id, sp(a, 5) } end
			end
		end
	end

	-------------------------------------------------------------------------------------------------- start / stop
	function S.start()
		if S.on then return end
		S.game = U.game()
		S.on, S.t0, S.when = true, now(), os.date("%Y-%m-%d %H:%M:%S")
		-- (3.46) Trench: its advanced session first, so it doesn't wait behind the data dump below
		if S.game.id == "TR" and X.TRS then
			local okT, eT = pcall(X.TRS.start)
			if not okT and toast then toast("Trench hooks failed: " .. string.sub(tostring(eT), 1, 120)) end
		end
		S.conns, S.hooked = {}, setmetatable({}, { __mode = "k" })
		S.events, S.inCount, S.outCount, S.moments, S.lastSent = {}, {}, {}, {}, {}
		S.fighters, S.fOrder, S.weapons, S.wOrder = setmetatable({}, { __mode = "k" }), {}, {}, {}
		S.actions, S.byAnim, S.inputs, S.myAct, S.myPrev = {}, {}, {}, nil, nil
		S.view, S.camL, S.cutscenes, S.cut, S.jitter, S.shakes, S.lseen = {}, {}, {}, nil, {}, {}, setmetatable({}, { __mode = "k" })
		S.fx, S.fxOrder, S.fxSeen, S.fxLog, S.emits, S.sounds, S.sseen = {}, {}, setmetatable({}, { __mode = "k" }), {}, {}, {}, setmetatable({}, { __mode = "k" })
		S.data, S.animIndex, S.saves, S.hud = {}, {}, {}, {}
		S.oldUIMax, S.oldWatch = C.UIMaxChanges, C.UIWatchMax
		C.UIMaxChanges, C.UIWatchMax = math.max(C.UIMaxChanges, 200000), math.max(C.UIWatchMax, 2500)
		HK.on, HK.q2, HK.rets = true, true, true
		-- remotes
		if S.game.net then
			local okN, nN = pcall(U.cwNames)
			S.cwNamed = okN and nN or ("failed: " .. tostring(nN))
		end
		U.hookRemotes(REP)
		conn(REP.DescendantAdded, function(d)
			if S.on and (d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") or d:IsA("RemoteFunction")) then task.defer(function() pcall(U.hookRemotes, d.Parent or REP) end) end
		end)
		-- fighters: every model with a humanoid in the workspace (players' characters, NPCs, bosses)
		local function scan(root, depth)
			for _, c in root:GetChildren() do
				if U.isFighter(c) then pcall(U.fighter, c)
				elseif depth > 0 and (c:IsA("Folder") or c:IsA("Model")) then scan(c, depth - 1) end
			end
		end
		scan(workspace, 3)
		conn(workspace.DescendantAdded, function(d)
			if not S.on then return end
			if d:IsA("Humanoid") then task.delay(0.2, function() if d.Parent then pcall(U.fighter, d.Parent) end end)
			elseif S.FXC[d.ClassName] then task.defer(function() pcall(U.fx, d) end)
			elseif d:IsA("Sound") then pcall(U.sound, d) end
		end)
		for _, d in workspace:GetDescendants() do if d:IsA("Sound") then pcall(U.sound, d) end end
		for _, d in SND:GetDescendants() do if d:IsA("Sound") then pcall(U.sound, d) end end
		conn(SND.DescendantAdded, function(d) if S.on and d:IsA("Sound") then pcall(U.sound, d) end end)
		conn(LP.CharacterAdded, function(ch) task.delay(0.3, function() pcall(U.fighter, ch) end) end)
		-- inputs
		local function inp(io, gp2, down)
			if not S.on then return end
			local what = (down and "↓ " or "↑ ") .. (io.KeyCode ~= Enum.KeyCode.Unknown and io.KeyCode.Name or io.UserInputType.Name)
			if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.MouseWheel then return end
			local e = { t = now(), what = what .. (gp2 and " (UI)" or "") }
			S.inputs[#S.inputs + 1] = e
			if #S.inputs > 4000 then table.remove(S.inputs, 1) end
			cap(S.events, { T(), "input", what, gp2 and "game-processed" or "" }, 60000)
		end
		conn(UIS.InputBegan, function(io, gp2) inp(io, gp2, true) end)
		conn(UIS.InputEnded, function(io, gp2) inp(io, gp2, false) end)
		conn(UIS.InputChanged, function(io) if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then S.lastMouse = now() end end)
		-- camera, shakes, lighting
		conn(RS.RenderStepped, function(dt) if S.on then pcall(U.camStep, dt) end end)
		local okS, nS = pcall(U.hookShakers)
		S.shakeHooks = okS and nS or ("failed: " .. tostring(nS))
		pcall(U.watchLighting)
		-- data, UI
		X.job(function() pcall(U.dumpData) end)
		if X.uiStart and not X.ui.on then pcall(X.uiStart, "session") S.ownUI = true end
		X.job(function()
			for _, g2 in PG:GetChildren() do
				if g2:IsA("LayerCollector") and not X.uiMine(g2) then
					X.check()
					cap(S.hud, { name = g2.Name, class = g2.ClassName, enabled = gp(g2, "Enabled"), tree = sf(X.snap, g2, { n = C.TreeNodes - C.UITreeNodes }) }, 120)
				end
			end
		end)
		task.spawn(function()
			while S.on do
				task.wait(60)
				if S.on then pcall(S.save, false) end
			end
		end)
		-- (3.42) Dueling: its own advanced session on top
		if S.game.id == "DU" and X.DUS then
			local okD, eD = pcall(X.DUS.start)
			if not okD and toast then toast("Dueling hooks failed: " .. string.sub(tostring(eD), 1, 120)) end
		end
		-- (3.43) Examination: its own advanced session on top
		if S.game.id == "EX" and X.EXS then
			local okE, eE = pcall(X.EXS.start)
			if not okE and toast then toast("Examination hooks failed: " .. string.sub(tostring(eE), 1, 120)) end
		end
		if toast then toast(S.game.title .. ((S.game.id == "DU" or S.game.id == "EX" or S.game.id == "TR") and " advanced" or "") .. " session: on - just play (saves every 60s)") end
	end
	function S.stop()
		if not S.on then return end
		S.on = false
		if X.DUS and X.DUS.on then pcall(X.DUS.stop) end
		if X.EXS and X.EXS.on then pcall(X.EXS.stop) end
		if X.TRS and X.TRS.on then pcall(X.TRS.stop) end
		for _, c in S.conns do pcall(function() c:Disconnect() end) end
		for _, F in pairs(S.fighters) do for _, c in F.conns do pcall(function() c:Disconnect() end) end end
		if S.ownUI and X.uiStop then
			local ok, r = pcall(X.uiStop, S.game.title .. " session UI")
			if ok then S.uiRec = r end
			S.ownUI = false
		end
		C.UIMaxChanges, C.UIWatchMax = S.oldUIMax or C.UIMaxChanges, S.oldWatch or C.UIWatchMax
		HK.on = Rec.state ~= "idle" or (X.ui and X.ui.on) or false
		HK.q2 = (X.PR and X.PR.on) or false
		HK.rets = false
		task.spawn(function()
			local w = 0
			while S.saving and w < 600 do task.wait(0.1) w = w + 1 end
			pcall(S.save, true)
		end)
	end

	-------------------------------------------------------------------------------------------------- write-ups
	local function treeText(a, tree, ind)
		if not tree then a(ind .. "nil") return end
		a(ind .. "function() return " .. string.gsub(X.treeLua(tree, ind), "^%s+", "") .. " end")
	end
	local function head(a, what)
		a("-- MoveLogger 3.47 · " .. S.game.title .. " session · " .. what .. " · " .. tostring(S.when) .. " · " .. fn(now() - (S.t0 or now()), 0) .. "s · place " .. tostring(game.PlaceId))
		a("-- (At / first numbers = seconds from the session start)")
	end
	local function cnt(t)
		local o = {}
		for k, n in pairs(t or {}) do o[#o + 1] = { k, n } end
		table.sort(o, function(x, y) return x[2] > y[2] end)
		local s = {}
		for i, p in o do if i > 200 then break end s[#s + 1] = "[" .. qs(p[1]) .. "] = " .. p[2] end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	local function row(e)
		local x = {}
		for i = 1, #e do
			local v = e[i]
			x[i] = type(v) == "string" and qs(v) or (type(v) == "number" and fn(v, 3)) or tostring(v)
		end
		return "{ " .. table.concat(x, ", ") .. " }"
	end
	function S.mainText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "the fight")
		a("-- Actions = every non-looped Action-priority animation by you (and anyone within 80 studs): Inputs / SentBefore = what you")
		a("-- pressed / sent in the 0.6s before it; SincePrev = from your previous action's start (the real swing delay / combo timing);")
		a("-- Hits = health others lost within 1.5s (After = seconds from its start = startup to the hit); Against = their block / parry /")
		a("-- stun / guard-break states changing during it; Self = yours; Recv = what the server sent in the 1.5s after; Markers = the")
		a("-- animation's own keyframe markers (time from its start, at speed 1).")
		a("return {")
		a("\tGame = " .. qs(S.game.title) .. ", Adapter = " .. qs(S.game.id) .. ", RemoteNames = " .. qs(tostring(S.cwNamed or "by instance name")) .. ", ShakeHooks = " .. qs(tostring(S.shakeHooks)) .. ",")
		a("\tByAnimation = { -- per animation: how often, its length / speed, how long it really played, startup to the first hit, damage, the gap to the next action")
		local keys = {}
		for k in pairs(S.byAnim) do keys[#keys + 1] = k end
		table.sort(keys, function(x, y) return S.byAnim[x].n > S.byAnim[y].n end)
		for _, k in keys do
			local st = S.byAnim[k]
			local tl = {}
			for t2 in pairs(st.tools) do tl[#tl + 1] = t2 end
			a(string.format("\t\t[%s] = { Id = %q, N = %d, Priority = %q, Tools = %s, Length = %s, Speed = %s, Played = %s, FirstHitAfter = %s, Damage = %s, SincePrevAction = %s, Markers = %s },",
				qs(k), tostring(st.id), st.n, st.prio, qs(table.concat(tl, ",")), stat(st.len), stat(st.speed), stat(st.played), stat(st.firstHit), stat(st.dmg), stat(st.gap), qs(st.markers or "")))
		end
		a("\t},")
		a("\tMoments = { -- parries / blocks / guard breaks / staggers / clashes / criticals / ultimates / finishers / cutscenes...: { At, who, kind, what, detail }")
		for _, e in S.moments do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tActions = {")
		for _, A in S.actions do
			local hs = {}
			for _, h in A.hits do hs[#hs + 1] = string.format("{ %s, After = %s, Damage = %s, Dist = %s }", qs(h.who), fn(h.after, 3), fn(h.dmg, 2), fn(h.dist, 1)) end
			a(string.format("\t\t{ At = %s, Who = %s, Tool = %s, Anim = %s, Id = %q, Priority = %q, Length = %s, Speed = %s, Played = %s, SincePrev = %s, Prev = %s,",
				fn(A.at, 3), qs(A.who), qs(A.tool or ""), qs(A.name), tostring(A.id), A.prio, fn(A.len, 3), fn(A.speed, 2), A.played and fn(A.played, 3) or "nil",
				A.sincePrev and fn(A.sincePrev, 3) or "nil", qs(A.prevName or "")))
			a("\t\t\tInputs = " .. deep(A.inputs or {}, 1) .. ", SentBefore = " .. deep(A.sentBefore or {}, 1) .. ", SentAfter = " .. deep(A.sentAfter, 1) .. ",")
			a("\t\t\tHits = { " .. table.concat(hs, ", ") .. " }, Against = " .. deep(A.against, 1) .. ", Self = " .. deep(A.self, 1) .. ", Recv = " .. deep(A.recv, 1) .. ", Markers = " .. qs(A.markers or "") .. " },")
		end
		a("\t},")
		a("\tWeapons = { -- every tool seen in a fighter's hands: who used it, its attributes, its model (builder)")
		a(X.TREEHEADER)
		for _, W in S.wOrder do
			local us = {}
			for u in pairs(W.users) do us[#us + 1] = u end
			a("\t\t{ Name = " .. qs(W.name) .. ", Users = " .. qs(table.concat(us, ",")) .. ", Attributes = " .. deep(W.attrs, 2) .. ", Tree = ")
			treeText(a, W.tree, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tAnimationNames = { -- every Animation the game keeps in ReplicatedStorage: id → where")
		for _, x in S.animIndex do a("\t\t{ " .. qs(x[1]) .. ", " .. qs(x[2]) .. " },") end
		a("\t},")
		a("\tSaves = {")
		for _, e in S.saves do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.charsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "fighters")
		a("return {")
		for _, F in S.fOrder do
			a("\t{ Who = " .. qs(F.who) .. ", Model = " .. qs(F.m.Name) .. ", Seen = " .. fn(F.born, 2) .. ", Log = { -- { At, kind, what, detail }")
			for _, e in F.log do a("\t\t" .. row(e) .. ",") end
			a("\t} },")
		end
		a("}")
		return table.concat(L, "\n")
	end
	function S.eventsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "remotes and inputs")
		a("return {")
		a("\tReceived = " .. cnt(S.inCount) .. ",")
		a("\tSent = " .. cnt(S.outCount) .. ",")
		a("\tTimeline = { -- { At, ⇠ from the server / ⇢ you sent / input, name, args }")
		for _, e in S.events do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.dataText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 32 == 0 then X.breathe() end end
		head(a, "the game's data modules")
		a("return {")
		for _, d in S.data do
			a("\t[" .. qs(d.path) .. "] = " .. d.text .. ",")
		end
		a("}")
		return table.concat(L, "\n")
	end
	function S.viewText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "camera, shakes, cutscenes, lighting")
		a("-- Cutscenes: each stretch with the camera Scriptable: { t, camera CFrame (world), FOV, camera from your root } at 60/s.")
		a("-- Shakes: the game's shake module's calls (its numbers as passed). Jitter: frames where the camera moved / turned against")
		a("-- your root by more than 0.08 studs / 1.2° with no mouse / touch input that frame { At, studs, degrees }.")
		a("return {")
		a("\tShakes = {")
		for _, e in S.shakes do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tCutscenes = {")
		for _, c in S.cutscenes do
			a("\t\t{ At = " .. fn(c.at, 3) .. ", Duration = " .. fn(c.dur or 0, 3) .. ", After = " .. qs(c.before or "") .. ", Path = {")
			for _, p in c.path do a("\t\t\t{ " .. fn(p[1], 3) .. ", " .. qs(p[2]) .. ", " .. fn(p[3], 2) .. ", " .. qs(p[4]) .. " },") end
			a("\t\t} },")
		end
		a("\t},")
		a("\tChanges = {")
		for _, e in S.view do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tJitter = {")
		for _, e in S.jitter do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.fxText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "effects and sounds")
		a(X.TREEHEADER)
		a("return {")
		a("\tEmits = " .. cnt(S.emits) .. ",")
		a("\tEffects = {")
		for _, k in S.fxOrder do
			local E = S.fx[k]
			local ow = {}
			for o in pairs(E.owners) do ow[#ow + 1] = o end
			a("\t\t{ Key = " .. qs(k) .. ", Class = " .. qs(E.class) .. ", N = " .. E.n .. ", First = " .. fn(E.first, 2) .. ", On = " .. qs(table.concat(ow, ",")) .. ", Trees = {")
			for _, tr in E.trees do
				a("\t\t\t{ At = " .. fn(tr[1], 2) .. ", Tree = ")
				treeText(a, tr[2], "\t\t\t\t")
				a("\t\t\t},")
			end
			a("\t\t} },")
		end
		a("\t},")
		a("\tTimeline = { -- { At, effect, on whom, last remote in }")
		for _, e in S.fxLog do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tSounds = { -- { At, name, id, volume, speed, on }")
		for _, e in S.sounds do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function S.save(final)
		if not S.t0 or typeof(writefile) ~= "function" or S.saving then return end
		S.saving = true
		local okAll, eAll = pcall(function()
			local tag = "MoveLogger_" .. S.game.tag
			local note = {}
			local main
			for _, f in { { tag .. ".txt", S.mainText }, { tag .. "_chars.txt", S.charsText }, { tag .. "_events.txt", S.eventsText }, { tag .. "_data.txt", S.dataText },
				{ tag .. "_view.txt", S.viewText }, { tag .. "_fx.txt", S.fxText } } do
				local ok, txt = X.build(f[2])
				if ok and txt then
					if f[1] == tag .. ".txt" then main = txt end
					local okW, eW = pcall(writefile, f[1], txt)
					if not okW then note[#note + 1] = f[1] .. ": " .. tostring(eW) end
				else
					note[#note + 1] = f[1] .. ": " .. tostring(txt)
					pcall(writefile, (string.gsub(f[1], "%.txt$", "_error.txt")), "-- the write-up failed at " .. fn(T(), 1) .. "s: " .. tostring(txt))
				end
			end
			-- (3.42) the Dueling session's own files
			if S.game.id == "DU" and X.DUS and X.DUS.t0 then
				local okD, eD = pcall(X.DUS.save, tag, note)
				if not okD then note[#note + 1] = "dueling: " .. tostring(eD) end
			end
			-- (3.43) the Examination session's own files
			if S.game.id == "EX" and X.EXS and X.EXS.t0 then
				local okE, eE = pcall(X.EXS.save, tag, note)
				if not okE then note[#note + 1] = "examination: " .. tostring(eE) end
			end
			-- (3.44) the Trench session's own files
			if S.game.id == "TR" and X.TRS and X.TRS.t0 then
				local okT, eT = pcall(X.TRS.save, tag, note)
				if not okT then note[#note + 1] = "trench: " .. tostring(eT) end
			end
			-- (the UI: the recorder's own write-up, then the HUD as it was at the start)
			local Ur = X.ui
			local r = S.uiRec
			if not r and Ur and Ur.on then
				r = { index = 0, name = S.game.title .. " session UI (so far)", when = os.date("%Y-%m-%d %H:%M:%S"), duration = os.clock() - Ur.t0, events = Ur.ev, popups = Ur.popups,
					viewports = Ur.viewports, anims = Ur.anims, changes = Ur.nchg, placeId = game.PlaceId, game = GAME.name }
			end
			if r and X.Out and X.Out.ui then
				local ok2, t2 = X.build(X.Out.ui, r)
				if ok2 and t2 then
					local hl = { t2, "", "-- the HUD at the session start (builders)", "return {" }
					for _, h in S.hud do
						hl[#hl + 1] = "\t{ Name = " .. qs(h.name) .. ", Class = " .. qs(h.class) .. ", Enabled = " .. tostring(h.enabled) .. ", Tree = "
						local sub = {}
						treeText(function(s) sub[#sub + 1] = s end, h.tree, "\t\t")
						hl[#hl + 1] = table.concat(sub, "\n") .. " },"
					end
					hl[#hl + 1] = "}"
					local okW, eW = pcall(writefile, tag .. "_ui.txt", table.concat(hl, "\n"))
					if not okW then note[#note + 1] = "ui: " .. tostring(eW) end
				else
					note[#note + 1] = "ui: " .. tostring(t2)
				end
			end
			cap(S.saves, { T(), #note == 0 and "ok" or table.concat(note, " · ") }, 200)
			if #note > 0 and toast then toast(S.game.title .. " session save problem: " .. string.sub(table.concat(note, " · "), 1, 140)) end
			if final then
				if main and copyText then pcall(copyText, main, S.game.title .. " session") end
				if toast then toast(S.game.title .. " session saved → " .. tag .. " / _chars / _events / _data / _view / _fx / _ui" .. (S.game.id == "DU" and " / _actions / _combat / _match / _models" or "") .. ((S.game.id == "EX" or S.game.id == "TR") and " / _guns / _enemies / _combat / _mission" or "") .. " .txt") end
			end
		end)
		S.saving = false
		if not okAll and toast then toast(S.game.title .. " session save failed: " .. string.sub(tostring(eAll), 1, 120)) end
	end
end

-- DUELING ADAPTER + ADVANCED SESSION (3.42) ----------------------------------------------------------------------------
-- Dueling has its own character system: models tagged "CustomCharacter" (attributes UserId / UniqueCharacterId / Health /
-- Posture / UltimateEnergy / EquippedWeapon...), moved by the server in batches, and an ActionManager per character
-- that runs every action (BasicAttack / Block / Dodge / Jump / Stagger / CriticalStrike / UltimateAbility / Death and the
-- weapons' own action modules). Humanoid health never moves, so a generic logger sees almost nothing of the fight.
-- This reads the game's own pieces (GameManager → CharacterController → your character handler → its ActionManager)
-- and, with the fighting-game session, also writes (Record tab → Session, while in Dueling):
--   dueling_actions.txt  every action YOUR ActionManager ran: module / type / id / properties, what came before it,
--                        how long it lasted, how it ended, every call on it with its time from the start (Confirm,
--                        ConfirmImpact, SetIsPaused, PerformJump, CompleteSequence, Cancel...), your block strength /
--                        dodge + jump stamina / next light + heavy attack names at its start; and per action the
--                        averages (length, the first ConfirmImpact = the real hit frame, gap to the next)
--   dueling_combat.txt   impacts on you (RegisterImpact + the game's own resolution: Parry / Block / Dodge / Hit with its
--                        stagger), staggers, mini-stuns, block on / off, your parry / block / dodge windows (the
--                        handler's own Is* flags, start → end = their real lengths), every other fighter's actions
--                        (SwitchToActionModule from the server), health / posture / ult energy changes on everyone with
--                        who was hitting them, and every combat remote both ways (PlayerCharacter / Combat / Hazard /
--                        SpecialAnimation / MiniBossFight / Props) with the characters in them named
--   dueling_match.txt    the match: Match / Cinematic / Matchmaking / Tutorial remotes, your player's attributes, round flow
--   dueling_models.txt   how the game is wired: your handler's and ActionManager's fields (names + types + values), the
--                        loaded actions (name → module, the module's table), each fighter's model as a builder once per
--                        weapon
X.DUS = { on = false }
do
	local D = X.DUS
	local U = {}
	D.U = U
	function U.T() return rd(now() - (D.t0 or now()), 3) end
	function U.cap(l, x, n) if #l < n then l[#l + 1] = x return true end return false end
	function U.one(v)
		local ok, s = pcall(ser, v)
		return ok and s or tostring(v)
	end
	-- (a character model → who: you / the player / npc)
	function U.who(m)
		if typeof(m) ~= "Instance" then return nil end
		if not m:IsA("Model") then m = m:FindFirstAncestorWhichIsA("Model") or m end
		local uid = m:GetAttribute("UserId")
		if uid then
			if uid == LP.UserId then return "you" end
			local pl = P:GetPlayerByUserId(uid)
			return pl and pl.Name or ("user" .. tostring(uid))
		end
		local n = m:GetAttribute("NPCUsername") or m:GetAttribute("DisplayName") or m:GetAttribute("CustomName")
		return "npc:" .. tostring(n or m.Name)
	end
	function U.isChar(v)
		return typeof(v) == "Instance" and v:IsA("Model") and (v:GetAttribute("UniqueCharacterId") ~= nil or v:GetAttribute("UserId") ~= nil)
	end
	-- (args written out, characters named)
	function U.args(a, n, lim)
		local o = {}
		for i = 1, (n or a.n or #a) do
			local v = a[i]
			if U.isChar(v) then o[i] = "<char " .. tostring(U.who(v)) .. ">"
			elseif typeof(v) == "Instance" then o[i] = "<" .. v.ClassName .. " " .. sp(v, 4) .. ">"
			else o[i] = U.one(v) end
		end
		return string.sub(table.concat(o, ", "), 1, lim or 1500)
	end
	function U.full(v, d)
		local ok, s = pcall(X.NBS.deep, v, d or 0)
		return ok and s or U.one(v)
	end
	function U.flat(v)
		return (string.gsub(U.full(v, 0), "%s*\n%s*", " "))
	end
	function U.mod(x)
		if typeof(x) == "Instance" then return sp(x, 5) end
		return tostring(x)
	end
	function U.dist(a, b)
		local ra = a and (a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart)
		local rb = b and (b:FindFirstChild("HumanoidRootPart") or b.PrimaryPart)
		if not (ra and rb) then return math.huge end
		return (ra.Position - rb.Position).Magnitude
	end

	-------------------------------------------------------------------------------------------------- the game's modules
	function U.cc()
		if D.CC then return D.CC end
		local gmM = REP:FindFirstChild("GameManager")
		if not gmM then return nil end
		local ok, GM = pcall(require, gmM)
		if not ok or type(GM) ~= "table" then D.ccErr = "GameManager: " .. tostring(GM) return nil end
		D.GM = GM
		local ok2, CC = pcall(function() return GM:GetController("CharacterController") end)
		if not ok2 or type(CC) ~= "table" then D.ccErr = "CharacterController: " .. tostring(CC) return nil end
		D.CC = CC
		return CC
	end
	function U.localHandler()
		local CC = U.cc()
		if not CC then return nil end
		local ok, H = pcall(function() return CC:GetLocalCharacterHandler() end)
		if ok and type(H) == "table" then return H end
		return CC.LoadedCharacterHandler
	end
	function U.amState(AM)
		if type(AM) ~= "table" then return nil end
		return string.format("block %s · dodge %s · jump %s · next L %s / H %s%s%s",
			fn(rawget(AM, "_blockStrength") or -1, 2), fn(rawget(AM, "_dodgeStamina") or -1, 2), fn(rawget(AM, "_jumpStamina") or -1, 2),
			tostring(rawget(AM, "_nextLightAttackName")), tostring(rawget(AM, "_nextHeavyAttackName")),
			rawget(AM, "CurrentMiniStun") and " · ministun" or "", rawget(AM, "_queuedActionType") and (" · queued " .. tostring(rawget(AM, "_queuedActionType"))) or "")
	end

	-------------------------------------------------------------------------------------------------- your actions
	D.ACTCALLS = { "Start", "Confirm", "ConfirmImpact", "SetIsPaused", "Cancel", "CompleteSequence", "PerformJump", "PrepareAttack",
		"FinishJump", "Resurrect", "SetToStopAction", "Release", "Parry", "Stagger", "Clash", "Hit", "Impact", "Complete", "End", "Finish" }
	function U.closeAct(H, how)
		local R = D.cur[H]
		if not R then return end
		D.cur[H] = nil
		R.dur = rd(now() - R.t0, 3)
		R.ended = how
		local A = R.obj
		R.obj = nil
		if type(A) == "table" then
			R.completed = rawget(A, "IsCompleted")
		end
		local st = D.stats[R.key]
		if st then st.len[#st.len + 1] = R.dur end
	end
	function U.openAct(H, A, name, props, via)
		local prev = D.cur[H]
		if prev then U.closeAct(H, "→ " .. tostring(name or "none")) end
		if type(A) ~= "table" then return end
		local typ = rawget(A, "ActionType") or (getmetatable(A) and getmetatable(A).ActionType)
		local key = tostring(name) .. (typ and typ ~= name and (" (" .. tostring(typ) .. ")") or "")
		local R = { t = U.T(), t0 = now(), key = key, name = U.mod(name), type = typ and tostring(typ) or nil, id = rawget(A, "ActionId"), via = via,
			props = U.flat(rawget(A, "Properties") or props), weapon = tostring(rawget(H, "EquippedWeapon")), am = U.amState(H.ActionManager),
			prev = prev and prev.key or nil, sincePrev = prev and rd(now() - prev.t0, 3) or nil, calls = {}, obj = A }
		-- (what you pressed / sent just before it - the fighting-game session keeps them)
		local F = X.FGS
		if F and F.on and F.inputs then
			local ins = {}
			for i = #F.inputs, 1, -1 do
				local e = F.inputs[i]
				if now() - e.t > 0.6 then break end
				table.insert(ins, 1, fn(e.t - now(), 3) .. " " .. e.what)
			end
			R.inputs = ins
		end
		U.cap(D.acts, R, 20000)
		D.cur[H] = R
		-- (for the damage rows: your latest action)
		local myM = rawget(H, "OriginalModel") or rawget(H, "Model") or LP.Character
		if typeof(myM) == "Instance" then D.lastAct[myM] = { t0 = R.t0, name = R.name } end
		local st = D.stats[key]
		if not st then
			st = { key = key, n = 0, len = {}, impact = {}, next = {}, props = R.props }
			D.stats[key] = st
			D.sOrder[#D.sOrder + 1] = key
		end
		st.n = st.n + 1
		if prev and D.stats[prev.key] then local ps = D.stats[prev.key] ps.next[#ps.next + 1] = R.sincePrev end
		-- (every call on the action, with its time from the start)
		for _, m in D.ACTCALLS do
			local f = A[m]
			if type(f) == "function" and rawget(A, m) == nil then
				A[m] = function(self, ...)
					if D.on and #R.calls < 40 then
						local a = table.pack(...)
						R.calls[#R.calls + 1] = fn(now() - R.t0, 3) .. " " .. m .. (a.n > 0 and ("(" .. U.args(a, a.n, 300) .. ")") or "")
						if m == "ConfirmImpact" and not R.impactAt then
							R.impactAt = rd(now() - R.t0, 3)
							st.impact[#st.impact + 1] = R.impactAt
						end
					end
					return f(self, ...)
				end
			end
		end
	end
	-- (the ActionManager's own methods, wrapped on the instance - put back when the session stops)
	D.AMCALLS = { "SwitchToAction", "SwitchToActionModule", "SwitchBlock", "Stagger", "MiniStun", "RegisterImpact", "_computeImpactResolution",
		"SwapWeapon", "SetNextLightAttackName", "SetNextHeavyAttackName", "TryQueueBasicAttack", "TryQueueJump", "_clearQueuedAction",
		"_resolveImpact", "LoadAction" }
	function U.onAM(H, m, a, r)
		local t = U.T()
		if m == "SwitchToAction" then
			if a[1] == nil then
				U.closeAct(H, "→ none")
				U.cap(D.combat, { t, "you", "action", "none" }, 60000)
			else
				U.openAct(H, r[1], a[1], a[2], D.viaModule)
				U.cap(D.combat, { t, "you", "action", U.mod(a[1]), U.flat(a[2]) }, 60000)
			end
		elseif m == "SwitchToActionModule" then
			-- (logged by the SwitchToAction it makes)
		elseif m == "SwitchBlock" then
			U.cap(D.combat, { t, "you", a[1] and "block on" or "block off", U.flat(a[2]), U.amState(H.ActionManager) }, 60000)
			if a[1] then D.blockAt = now() elseif D.blockAt then
				U.cap(D.combat, { t, "you", "block held", fn(now() - D.blockAt, 3) .. "s" }, 60000)
				D.blockAt = nil
			end
		elseif m == "_computeImpactResolution" then
			local res = {}
			for i = 1, r.n do res[i] = U.flat(r[i]) end
			U.cap(D.impacts, { t = t, data = U.full(a[1], 1), result = res, state = U.amState(H.ActionManager),
				flags = U.flags(H) }, 4000)
			U.cap(D.combat, { t, "you", "impact resolved", string.sub(table.concat(res, " | "), 1, 1200) }, 60000)
		elseif m == "LoadAction" then
			U.cap(D.loaded, { t, U.mod(a[1]), U.mod(a[2]) }, 3000)
		else
			U.cap(D.combat, { t, "you", m, U.args(a, a.n, 900), r.n > 0 and ("→ " .. U.args(r, r.n, 300)) or "" }, 60000)
		end
	end
	function U.flags(H)
		local o = {}
		for k, v in pairs(H) do
			if type(k) == "string" and type(v) == "boolean" and v and (string.sub(k, 1, 2) == "Is" or string.sub(k, 1, 3) == "Can") then o[#o + 1] = k end
		end
		table.sort(o)
		return table.concat(o, " ")
	end
	function U.hookHandler(H)
		if type(H) ~= "table" or D.hookedH[H] then return end
		local AM = rawget(H, "ActionManager") or H.ActionManager
		if type(AM) ~= "table" then return end
		D.hookedH[H] = true
		D.myH = H
		for _, m in D.AMCALLS do
			local f = AM[m]
			if type(f) == "function" then
				local was = rawget(AM, m)
				D.restore[#D.restore + 1] = { AM, m, was }
				AM[m] = function(self, ...)
					if not D.on then return f(self, ...) end
					local a = table.pack(...)
					if m == "SwitchToActionModule" then D.viaModule = U.mod(a[1]) end
					local r = table.pack(f(self, ...))
					if m == "SwitchToActionModule" then D.viaModule = nil end
					pcall(U.onAM, H, m, a, r)
					return table.unpack(r, 1, r.n)
				end
			end
		end
		-- (the handler's signals)
		for _, sn in { "EquippedWeaponChanged" } do
			local sig = rawget(H, sn) or H[sn]
			if type(sig) == "table" and type(sig.Connect) == "function" then
				local ok, c = pcall(function() return sig:Connect(function() if D.on then U.cap(D.combat, { U.T(), "you", sn, tostring(rawget(H, "EquippedWeapon")) }, 60000) end end) end)
				if ok and c then D.sigs[#D.sigs + 1] = c end
			end
		end
		-- (how it's wired: the handler's and ActionManager's fields, and the actions it has loaded)
		U.cap(D.wiring, { what = "your character handler", text = U.fields(H) }, 40)
		U.cap(D.wiring, { what = "its ActionManager", text = U.fields(AM) }, 40)
		local la = rawget(AM, "LoadedActions")
		if type(la) == "table" then
			for k, mod in pairs(la) do
				if not D.actMods[tostring(k)] then
					D.actMods[tostring(k)] = true
					U.cap(D.actDump, { name = U.mod(k), text = U.full(mod, 1) }, 400)
				end
			end
		end
		U.cap(D.combat, { U.T(), "you", "handler hooked", tostring(rawget(H, "EquippedWeapon")), U.amState(AM) }, 60000)
	end
	function U.fields(t)
		local o = {}
		local keys = {}
		for k in pairs(t) do keys[#keys + 1] = k end
		table.sort(keys, function(x, y) return tostring(x) < tostring(y) end)
		for _, k in keys do
			local v = rawget(t, k)
			local tv = typeof(v)
			local s
			if tv == "table" then
				local mt = getmetatable(v)
				local n = 0
				for _ in pairs(v) do n = n + 1 end
				s = "table (" .. n .. " keys" .. (mt and ", has metatable" or "") .. ")"
			elseif tv == "function" then s = "function"
			elseif tv == "Instance" then s = "<" .. v.ClassName .. " " .. sp(v, 4) .. ">"
			else s = U.one(v) end
			o[#o + 1] = "\t" .. tostring(k) .. " = " .. s
		end
		local mt = getmetatable(t)
		if type(mt) == "table" then
			local idx = rawget(mt, "__index")
			local m2 = {}
			if type(idx) == "table" then
				local guard = 0
				while type(idx) == "table" and guard < 6 do
					for k, v in pairs(idx) do if type(v) == "function" then m2[#m2 + 1] = tostring(k) end end
					local mt2 = getmetatable(idx)
					idx = mt2 and rawget(mt2, "__index")
					guard = guard + 1
				end
			end
			table.sort(m2)
			o[#o + 1] = "\t-- methods: " .. table.concat(m2, ", ")
		end
		return table.concat(o, "\n")
	end

	-------------------------------------------------------------------------------------------------- your windows (Is* flags)
	function U.step()
		local H = D.myH
		if not H then return end
		local seen = {}
		for k, v in pairs(H) do
			if type(k) == "string" and type(v) == "boolean" and (string.sub(k, 1, 2) == "Is" or string.sub(k, 1, 3) == "Can") and k ~= "IsBaseLoaded" and k ~= "IsLocalPlayer" then
				seen[k] = true
				local was = D.flagOn[k]
				if v and not was then
					D.flagOn[k] = now()
					U.cap(D.combat, { U.T(), "you", k .. " on", U.amState(H.ActionManager) }, 60000)
				elseif not v and was then
					local len = rd(now() - was, 3)
					D.flagOn[k] = nil
					U.cap(D.combat, { U.T(), "you", k .. " off", len .. "s" }, 60000)
					local w = D.windows[k]
					if not w then w = {} D.windows[k] = w end
					w[#w + 1] = len
				end
			end
		end
		-- (the ActionManager's queued action)
		local AM = H.ActionManager
		local q = type(AM) == "table" and rawget(AM, "_queuedActionType") or nil
		if q ~= D.lastQ then
			U.cap(D.combat, { U.T(), "you", "queued", tostring(q), q and U.flat(rawget(AM, "_queuedActionProperties")) or "" }, 60000)
			D.lastQ = q
		end
	end

	-------------------------------------------------------------------------------------------------- every fighter
	D.WATCH = { Health = true, Posture = true, UltimateEnergy = true }
	function U.char(m)
		if D.chars[m] or not U.isChar(m) then return end
		local Cc = { m = m, who = U.who(m), last = {}, conns = {} }
		D.chars[m] = Cc
		D.cOrder[#D.cOrder + 1] = Cc
		U.cap(D.combat, { U.T(), Cc.who, "seen", U.flat(m:GetAttributes()) }, 60000)
		for k in pairs(D.WATCH) do Cc.last[k] = m:GetAttribute(k) end
		Cc.conns[#Cc.conns + 1] = m.AttributeChanged:Connect(function(k)
			if not D.on then return end
			local v = m:GetAttribute(k)
			if D.WATCH[k] and type(v) == "number" then
				local was = Cc.last[k]
				Cc.last[k] = v
				local d = type(was) == "number" and (v - was) or nil
				local row = { U.T(), Cc.who, k, fn(v, 2), d and ((d >= 0 and "+" or "") .. fn(d, 2)) or "" }
				-- (lost health / posture: whose action did it - the nearest other fighter's latest action)
				if d and d < 0 and k ~= "UltimateEnergy" then
					local by, bd = nil, math.huge
					for m2, C2 in D.chars do
						local la = D.lastAct[m2]
						if m2 ~= m and la and now() - la.t0 < 2 then
							local dist = U.dist(m, m2)
							if dist < bd and dist < 40 then by, bd = C2.who .. " " .. la.name .. " (+" .. fn(now() - la.t0, 3) .. "s, " .. fn(dist, 1) .. " studs)", dist end
						end
					end
					row[#row + 1] = by or "?"
					U.cap(D.damage, { t = row[1], who = Cc.who, what = k, v = v, d = d, by = by }, 20000)
					if k == "Health" and X.FGS and X.FGS.on then
						-- (the fighting-game session's hit attribution: give it this hit)
						local F = X.FGS.fighters and X.FGS.fighters[m]
						if F and X.FGS.onHurt then pcall(X.FGS.onHurt, F, -d) end
					end
				end
				U.cap(D.combat, row, 60000)
			else
				U.cap(D.attrs, { U.T(), Cc.who, k, U.one(v) }, 60000)
				if k == "EquippedWeapon" or k == "CurrentWeapon" then pcall(U.model, m, Cc) end
			end
		end)
		pcall(U.model, m, Cc)
	end
	-- (each fighter's model as a builder, once per weapon - the weapon models hang on it)
	function U.model(m, Cc)
		local key = Cc.who .. " · " .. tostring(m:GetAttribute("EquippedWeapon") or m:GetAttribute("CurrentWeapon") or "-")
		if D.models[key] or #D.mOrder >= 16 then return end
		local M = { key = key, at = U.T() }
		D.models[key] = M
		D.mOrder[#D.mOrder + 1] = M
		task.delay(1, function()
			X.job(function() M.tree = sf(X.snap, m, { n = C.TreeNodes - 2500 }) end)
		end)
	end
	-- (the others' actions: the server tells every client which action module each character switched to)
	function U.remoteAct(m, mod, props)
		if not U.isChar(m) then return end
		local who = U.who(m)
		local prev = D.lastAct[m]
		local now0 = now()
		local R = { t = U.T(), t0 = now0, who = who, name = U.mod(mod), props = U.flat(props), sincePrev = prev and rd(now0 - prev.t0, 3) or nil, prev = prev and prev.name or nil }
		if prev and not prev.dur then prev.dur = rd(now0 - prev.t0, 3) end
		D.lastAct[m] = R
		U.cap(D.others, R, 20000)
	end

	-------------------------------------------------------------------------------------------------- remotes
	D.GROUPS = { PlayerCharacter = "combat", Combat = "combat", Hazard = "combat", SpecialAnimation = "combat", MiniBossFight = "combat", Props = "combat",
		Character = "combat", Match = "match", Cinematic = "match", Matchmaking = "match", Tutorial = "match", Warnings = "match", CustomMatch = "match",
		Party = "match", SequenceInventory = "match", WeaponInventory = "match", Achievements = "match", EventProgress = "match", ArrivalQueue = "match" }
	D.NOISY = { UpdateCharacterBatchCFrame = true, UpdateCharacterCFrame = true, SetDesiredMoveDirection = true, SetDesiredLookDirection = true, UpdatePing = true,
		UpdateDistanceTraveled = true }
	function U.groupOf(re)
		local rm = REP:FindFirstChild("Remotes")
		if not rm or not re:IsDescendantOf(rm) then return nil end
		local x = re
		while x.Parent and x.Parent ~= rm do x = x.Parent end
		return D.GROUPS[x.Name] or "match", string.sub(sp(re, 4), 1)
	end
	function U.relPath(re)
		local rm = REP:FindFirstChild("Remotes")
		local o, x = {}, re
		while x and x ~= rm and x ~= REP do table.insert(o, 1, x.Name) x = x.Parent end
		return table.concat(o, ".")
	end
	function U.recv(re, a)
		if not D.on then return end
		local p = U.relPath(re)
		D.inCount[p] = (D.inCount[p] or 0) + 1
		if D.NOISY[re.Name] then return end
		local grp = U.groupOf(re) or "match"
		local row = { U.T(), "⇠", p, U.args(a, a.n) }
		U.cap(grp == "combat" and D.combat or D.match, row, 60000)
		if re.Name == "SwitchToActionModule" then pcall(U.remoteAct, a[1], a[2], a[3]) end
	end
	function D.hk(kind, inst, a3, a4)
		if kind ~= "Out" or typeof(inst) ~= "Instance" or not D.on then return end
		local grp = U.groupOf(inst)
		if not grp then return end
		local p = U.relPath(inst)
		D.outCount[p] = (D.outCount[p] or 0) + 1
		if D.NOISY[inst.Name] then return end
		local a = type(a3) == "table" and a3 or { n = 0 }
		U.cap(grp == "combat" and D.combat or D.match, { U.T(), "⇢", p, U.args(a, a.n or #a), tostring(a4 or "") }, 60000)
	end
	function U.hookRemotes()
		local rm = REP:FindFirstChild("Remotes")
		if not rm then return end
		for _, re in rm:GetDescendants() do
			if (re:IsA("RemoteEvent") or re:IsA("UnreliableRemoteEvent")) and not D.hooked[re] then
				D.hooked[re] = true
				D.conns[#D.conns + 1] = re.OnClientEvent:Connect(function(...) pcall(U.recv, re, table.pack(...)) end)
			end
		end
	end

	-------------------------------------------------------------------------------------------------- start / stop
	function D.start()
		if D.on then return end
		D.on, D.t0, D.when = true, now(), os.date("%Y-%m-%d %H:%M:%S")
		D.conns, D.sigs, D.restore, D.hooked, D.hookedH = {}, {}, {}, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
		D.cur, D.acts, D.stats, D.sOrder, D.combat, D.impacts, D.match, D.attrs, D.damage = setmetatable({}, { __mode = "k" }), {}, {}, {}, {}, {}, {}, {}, {}
		D.chars, D.cOrder, D.lastAct, D.others, D.models, D.mOrder = setmetatable({}, { __mode = "k" }), {}, setmetatable({}, { __mode = "k" }), {}, {}, {}
		D.flagOn, D.windows, D.wiring, D.actDump, D.actMods, D.loaded, D.inCount, D.outCount = {}, {}, {}, {}, {}, {}, {}, {}
		D.lpAttrs = {}
		D.myH, D.lastQ, D.blockAt = nil, nil, nil
		-- (remotes)
		pcall(U.hookRemotes)
		local rm = REP:FindFirstChild("Remotes")
		if rm then D.conns[#D.conns + 1] = rm.DescendantAdded:Connect(function() task.defer(function() pcall(U.hookRemotes) end) end) end
		-- (your handler: now, and every time your character loads)
		local CC = U.cc()
		if CC then
			pcall(function() U.hookHandler(U.localHandler()) end)
			local sig = rawget(CC, "LocalCharacterLoaded") or CC.LocalCharacterLoaded
			if type(sig) == "table" and type(sig.Connect) == "function" then
				local ok, c = pcall(function() return sig:Connect(function(H) task.defer(function() pcall(U.hookHandler, H) end) end) end)
				if ok and c then D.sigs[#D.sigs + 1] = c end
			end
		end
		D.conns[#D.conns + 1] = LP.CharacterAdded:Connect(function()
			task.delay(1, function() if D.on then pcall(function() U.hookHandler(U.localHandler()) end) end end)
		end)
		-- (every fighter)
		local CSv = game:GetService("CollectionService")
		for _, m in CSv:GetTagged("CustomCharacter") do pcall(U.char, m) end
		D.conns[#D.conns + 1] = CSv:GetInstanceAddedSignal("CustomCharacter"):Connect(function(m) task.delay(0.3, function() if D.on then pcall(U.char, m) end end) end)
		D.conns[#D.conns + 1] = CSv:GetInstanceRemovedSignal("CustomCharacter"):Connect(function(m)
			local Cc = D.chars[m]
			if Cc and D.on then
				U.cap(D.combat, { U.T(), Cc.who, "gone", "" }, 60000)
				for _, c in Cc.conns do pcall(function() c:Disconnect() end) end
				D.chars[m] = nil
			end
		end)
		-- (your player: match state lives in its attributes)
		for k, v in LP:GetAttributes() do D.lpAttrs[#D.lpAttrs + 1] = { 0, k, U.one(v) } end
		D.conns[#D.conns + 1] = LP.AttributeChanged:Connect(function(k)
			if D.on then
				local v = LP:GetAttribute(k)
				U.cap(D.lpAttrs, { U.T(), k, U.one(v) }, 20000)
				U.cap(D.match, { U.T(), "player attr", k, U.one(v) }, 60000)
			end
		end)
		D.conns[#D.conns + 1] = REP.AttributeChanged:Connect(function(k)
			if D.on then U.cap(D.match, { U.T(), "ReplicatedStorage attr", k, U.one(REP:GetAttribute(k)) }, 60000) end
		end)
		-- (your windows, every frame)
		D.conns[#D.conns + 1] = RS.RenderStepped:Connect(function() if D.on then pcall(U.step) end end)
		if not CC and toast then toast("Dueling: couldn't reach the game's CharacterController (" .. tostring(D.ccErr) .. ") - remotes and attributes only") end
	end
	function D.stop()
		if not D.on then return end
		D.on = false
		for _, c in D.conns do pcall(function() c:Disconnect() end) end
		for _, c in D.sigs do pcall(function() c:Disconnect() end) end
		for _, Cc in D.cOrder do for _, c in Cc.conns do pcall(function() c:Disconnect() end) end end
		-- (the ActionManager as it was)
		for i = #D.restore, 1, -1 do
			local r = D.restore[i]
			pcall(function() r[1][r[2]] = r[3] end)
		end
		D.restore = {}
		for H in pairs(D.cur) do U.closeAct(H, "session stopped") end
	end

	-------------------------------------------------------------------------------------------------- write-ups
	local function head(a, what)
		a("-- MoveLogger 3.47 · Dueling session (advanced) · " .. what .. " · " .. tostring(D.when) .. " · " .. fn(now() - (D.t0 or now()), 0) .. "s · place " .. tostring(game.PlaceId))
		a("-- (first numbers = seconds from the session start)")
	end
	local function row(e)
		local x = {}
		for i = 1, #e do
			local v = e[i]
			x[i] = type(v) == "string" and qs(v) or (type(v) == "number" and fn(v, 3)) or tostring(v)
		end
		return "{ " .. table.concat(x, ", ") .. " }"
	end
	local function stat(list)
		if not list or #list == 0 then return "nil" end
		local mn, mx, sum = math.huge, -math.huge, 0
		for _, x in list do mn = math.min(mn, x) mx = math.max(mx, x) sum = sum + x end
		return string.format("{ Min = %s, Avg = %s, Max = %s, N = %d }", fn(mn, 3), fn(sum / #list, 3), fn(mx, 3), #list)
	end
	local function cnt(t)
		local o = {}
		for k, n in pairs(t or {}) do o[#o + 1] = { k, n } end
		table.sort(o, function(x, y) return x[2] > y[2] end)
		local s = {}
		for i, p in o do if i > 300 then break end s[#s + 1] = "[" .. qs(p[1]) .. "] = " .. p[2] end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	function D.actionsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "your actions")
		a("-- Actions = every action your ActionManager switched to. Name = the action (a name, or the module it came from); Via = the")
		a("-- module when the server / a weapon switched to a module; Props = its Properties; AM = your block strength / dodge + jump stamina /")
		a("-- next light + heavy attack names at its start; Inputs = what you pressed in the 0.6s before (seconds before it); SincePrev = from")
		a("-- the previous action's start; Dur / Ended = how long it ran and what replaced it; Calls = every call on it, seconds from its start")
		a("-- (ConfirmImpact = the hit landed, SetIsPaused = the hit-pause, Confirm = the server confirmed the attack...).")
		a("return {")
		a("\tByAction = { -- per action: how many, length, the first ConfirmImpact (= the real hit time), the gap to the next action")
		for _, k in D.sOrder do
			local st = D.stats[k]
			a("\t\t[" .. qs(k) .. "] = { N = " .. st.n .. ", Length = " .. stat(st.len) .. ", ImpactAt = " .. stat(st.impact) .. ", NextAfter = " .. stat(st.next) .. ",")
			a("\t\t\tFirstProps = " .. qs(string.sub(st.props or "", 1, 600)) .. " },")
		end
		a("\t},")
		a("\tWindows = { -- your handler's Is* / Can* flags: how long each stayed on (parry / block / dodge windows...)")
		for k, w in pairs(D.windows) do a("\t\t" .. k .. " = " .. stat(w) .. ",") end
		a("\t},")
		a("\tActions = {")
		for _, R in D.acts do
			a("\t\t{ At = " .. fn(R.t, 3) .. ", Name = " .. qs(R.name) .. ", Type = " .. qs(R.type) .. ", Id = " .. tostring(R.id) .. (R.via and (", Via = " .. qs(R.via)) or "")
				.. ", Weapon = " .. qs(R.weapon) .. ", Dur = " .. tostring(R.dur) .. ", Ended = " .. qs(R.ended) .. ", Completed = " .. tostring(R.completed)
				.. ", SincePrev = " .. tostring(R.sincePrev) .. ", Prev = " .. qs(R.prev) .. ",")
			a("\t\t\tAM = " .. qs(R.am) .. ",")
			if R.inputs and #R.inputs > 0 then a("\t\t\tInputs = { " .. table.concat((function() local o = {} for i, x in R.inputs do o[i] = qs(x) end return o end)(), ", ") .. " },") end
			a("\t\t\tProps = " .. qs(string.sub(R.props or "", 1, 1500)) .. ",")
			if #R.calls > 0 then
				local o = {}
				for i, x in R.calls do o[i] = qs(x) end
				a("\t\t\tCalls = { " .. table.concat(o, ", ") .. " },")
			end
			a("\t\t},")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function D.combatText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "combat")
		a("-- Timeline = everything in order: { At, who, what, ... }. \"⇠\" the server sent it, \"⇢\" you sent it (Remotes path, args with")
		a("-- characters named). Health / Posture / UltimateEnergy rows: { At, who, which, now, change, whose action it likely was (the")
		a("-- nearest other fighter's latest action within 2s) }. \"impact resolved\" = the game's own Parry / Block / Dodge / GetHit decision")
		a("-- for a hit on you (Impacts below has its full data). IsParrying on / off etc. = your handler's flags (off rows carry the length).")
		a("return {")
		a("\tRemotesIn = " .. cnt(D.inCount) .. ",")
		a("\tRemotesOut = " .. cnt(D.outCount) .. ",")
		a("\tDamage = { -- { At, who, Health / Posture, now, change, by }")
		for _, d in D.damage do a("\t\t{ " .. fn(d.t, 3) .. ", " .. qs(d.who) .. ", " .. qs(d.what) .. ", " .. fn(d.v, 2) .. ", " .. fn(d.d, 2) .. ", " .. qs(d.by or "?") .. " },") end
		a("\t},")
		a("\tImpacts = { -- hits that reached you, as the game resolved them")
		for _, I in D.impacts do
			a("\t\t{ At = " .. fn(I.t, 3) .. ", Flags = " .. qs(I.flags) .. ", AM = " .. qs(I.state) .. ",")
			local o = {}
			for i, x in I.result do o[i] = qs(x) end
			a("\t\t\tResult = { " .. table.concat(o, ", ") .. " },")
			a("\t\t\tData = " .. string.gsub(I.data or "nil", "\n", "\n\t\t\t") .. " },")
		end
		a("\t},")
		a("\tOthersActions = { -- every other fighter's action module (from SwitchToActionModule): { At, who, module, props, SincePrev, Dur, Prev }")
		for _, R in D.others do a("\t\t" .. row({ R.t, R.who, R.name, string.sub(R.props or "", 1, 900), R.sincePrev or -1, R.dur or -1, R.prev or "" }) .. ",") end
		a("\t},")
		a("\tAttributes = { -- every other attribute change on the fighters: { At, who, attribute, value }")
		for _, e in D.attrs do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tTimeline = {")
		for _, e in D.combat do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function D.matchText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "the match")
		a("return {")
		a("\tPlayerAttributes = { -- your player's attributes: { At, name, value } (At 0 = as they were at the start)")
		for _, e in D.lpAttrs do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tTimeline = { -- match / cinematic / matchmaking / tutorial / inventory remotes both ways, player attribute changes")
		for _, e in D.match do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function D.modelsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "how it's wired")
		a("-- Wiring = your character handler's and its ActionManager's fields (value or type) and methods; LoadedActions = the actions")
		a("-- your ActionManager has (name → the module's table, functions as names); LoadAction = what it loaded during the session;")
		a("-- Models = every fighter's model as a builder, once per weapon (the weapon model hangs on it).")
		if D.ccErr then a("-- (couldn't reach the CharacterController: " .. tostring(D.ccErr) .. ")") end
		a("return {")
		a("\tWiring = {")
		for _, w in D.wiring do
			a("\t\t[" .. qs(w.what) .. "] = [==[")
			a(w.text)
			a("]==],")
		end
		a("\t},")
		a("\tLoadedActions = {")
		for _, x in D.actDump do a("\t\t[" .. qs(x.name) .. "] = " .. string.gsub(x.text, "\n", "\n\t\t") .. ",") end
		a("\t},")
		a("\tLoadAction = {")
		for _, e in D.loaded do a("\t\t" .. row(e) .. ",") end
		a("\t},")
		a("\tModels = {")
		for _, M in D.mOrder do
			a("\t\t[" .. qs(M.key) .. "] = " .. (M.tree and ("function() return " .. string.gsub(X.treeLua(M.tree, "\t\t"), "^%s+", "") .. " end") or "nil") .. ",")
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function D.save(tag, note)
		if not D.t0 then return end
		for _, f in { { tag .. "_actions.txt", D.actionsText }, { tag .. "_combat.txt", D.combatText }, { tag .. "_match.txt", D.matchText }, { tag .. "_models.txt", D.modelsText } } do
			local ok, txt = X.build(f[2])
			if ok and txt then
				local okW, eW = pcall(writefile, f[1], txt)
				if not okW then note[#note + 1] = f[1] .. ": " .. tostring(eW) end
			else
				note[#note + 1] = f[1] .. ": " .. tostring(txt)
				pcall(writefile, (string.gsub(f[1], "%.txt$", "_error.txt")), "-- the write-up failed: " .. tostring(txt))
			end
		end
	end
end

-- EXAMINATION ADAPTER + ADVANCED SESSION (3.43) -----------------------------------------------------------------------
-- Examination (squad shooter / survival horror: infected, RIF soldiers, bosses, sectors and objectives). How it's built,
-- from its own client:
--   - remotes: most are named ones in ReplicatedStorage (ParryEvent, BashRequestV2, NeckSnapEvent, ExecutionCameraEvent,
--     QTE*, C4_*, Landmine_*, FlashbangVFX, HealRequest...), the rest go through its Network module (Assets.Modules.
--     Network - the same library as CombatW's: nameless remotes in ReplicatedStorage.Communication, named back from it)
--   - every bullet / blood / impact you see is the server's Network event "create" ("tracer", "bulletTracer", "magout",
--     "blood", "bloodHole", "meleeImpact", "axeExecutionImpact", "particle", "sound", "glass", "botChat"), run by
--     StarterPlayerScripts.ClientEvents
--   - guns are Tools with a "__listener" RemoteEvent and a "__bind" BindableEvent; the gun's code ("Client") is put in
--     the tool by the server when you get it - its settings live in that module's upvalues
--   - everyone (players, infected, RIF soldiers, bosses) is a Model in workspace.Characters with a Humanoid and value
--     objects (CharacterTeam, CanAttack, Tased, HitTokens, ImmuneToExecution, HellRunner, DoorOpener...); your character
--     also carries CharacterStates / GlobalStates / Values folders
--   - the mission: ReplicatedStorage.GameFlags (BoolValues), ActiveRadarObjectives / ActiveMinimapWaypoints, workspace
--     theme sounds
-- With the session on (Record tab → Session, in Examination), on top of the generic one, four more files:
--   exam_guns.txt     every gun you hold: its settings (the Client module's upvalues, written out), attributes, values,
--                     its __listener traffic both ways, every shot of yours and everyone's from the server's tracers
--                     (who, from / to, the gap to the previous one = the real fire rate), magazine drops (magout),
--                     your viewmodel (a builder once per gun, then its place from the camera 20/s while armed: sway,
--                     recoil after each shot, ADS FOV), and the damage your shots did (health drops on whoever was hit
--                     just after one of your tracers)
--   exam_enemies.txt  every infected / soldier / boss: its kind, values, health and speed, every animation it played
--                     (by kind, with lengths), its speeds (sampled), how it died and what killed it, and its attacks on
--                     you: your health dropping with the nearest one's action animation and the time from its start to
--                     the damage (the real wind-up), the distance, and any server event that came with it
--   exam_combat.txt   your fight: melee / bash / parry / execution / neck snap / QTE / grabs / stagger / flashbang /
--                     C4 / landmines / heals / infection remotes both ways, your health, your character's state folders
--                     (CharacterStates / GlobalStates / Values) and attributes changing, the camera during executions
--   exam_mission.txt  the run: every GameFlag changing, objectives and waypoints appearing / going, ReplicatedStorage /
--                     workspace attributes, the theme / alarm sounds as they play, mission remotes (announcements,
--                     dialogue, quests, post-game), where you were (1/s), and every class's loadout
X.EXS = { on = false }
do
	local E = X.EXS
	local U = {}
	E.U = U
	function U.T() return rd(now() - (E.t0 or now()), 3) end
	function U.cap(l, x, n) if #l < n then l[#l + 1] = x return true end return false end
	function U.one(v)
		local ok, s = pcall(ser, v)
		return ok and s or tostring(v)
	end
	function U.inc(t, k, n) t[k] = (t[k] or 0) + (n or 1) end
	function U.v3(v) return typeof(v) == "Vector3" and string.format("{%s,%s,%s}", fn(v.X, 2), fn(v.Y, 2), fn(v.Z, 2)) or "nil" end
	function U.cfs(cf)
		if typeof(cf) ~= "CFrame" then return "nil" end
		local rx, ry, rz = cf:ToOrientation()
		return string.format("{%s,%s,%s | %s,%s,%s}", fn(cf.X, 3), fn(cf.Y, 3), fn(cf.Z, 3), fn(math.deg(rx), 1), fn(math.deg(ry), 1), fn(math.deg(rz), 1))
	end
	function U.full(v, d)
		local ok, s = pcall(X.NBS.deep, v, d or 0)
		return ok and s or U.one(v)
	end
	function U.root(m) return m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart) end
	function U.hum(m) return m and m:FindFirstChildOfClass("Humanoid") end
	-- (a character → who: you / a player / the kind of NPC)
	function U.kind(m)
		local n = tostring(m.Name)
		n = string.gsub(n, "%s*%d+$", "")
		return n
	end
	function U.who(m)
		if typeof(m) ~= "Instance" then return nil end
		if not m:IsA("Model") then m = m:FindFirstAncestorWhichIsA("Model") or m end
		if m == LP.Character then return "you" end
		local pl = P:GetPlayerFromCharacter(m)
		if pl then return pl.Name end
		return "npc:" .. tostring(m.Name)
	end
	function U.charOf(i)
		local m = typeof(i) == "Instance" and (i:IsA("Model") and i or i:FindFirstAncestorWhichIsA("Model")) or nil
		while m and not U.hum(m) and m.Parent and m.Parent ~= workspace do
			m = m.Parent:FindFirstAncestorWhichIsA("Model") or nil
		end
		return m and U.hum(m) and m or nil
	end
	-- (args written out: characters and tools named)
	function U.args(a, n, lim)
		local o = {}
		for i = 1, (n or a.n or #a) do
			local v = a[i]
			if typeof(v) == "Instance" then
				local ch = U.charOf(v)
				if v:IsA("Tool") then o[i] = "<tool " .. v.Name .. " of " .. tostring(U.who(v.Parent) or sp(v.Parent, 2)) .. ">"
				elseif ch and ch == v then o[i] = "<char " .. tostring(U.who(v)) .. ">"
				elseif ch then o[i] = "<" .. v.ClassName .. " " .. v.Name .. " of " .. tostring(U.who(ch)) .. ">"
				else o[i] = "<" .. v.ClassName .. " " .. sp(v, 4) .. ">" end
			else
				o[i] = U.one(v)
			end
		end
		return string.sub(table.concat(o, ", "), 1, lim or 1500)
	end
	function U.nameOf(re)
		local F = X.FGS and X.FGS.U
		if F and F.nameOf then
			local ok, n = pcall(F.nameOf, re)
			if ok and n then return n end
		end
		return re.Name
	end

	-------------------------------------------------------------------------------------------------- remote groups
	E.COMBAT = { ParryEvent = true, ParryDamage = true, PunchEvent = true, BashRequestV2 = true, BashCooldownUI = true, NeckSnapEvent = true,
		ExecutionCameraEvent = true, ExecutionStingerEvent = true, ShoulderCheck = true, ShowKnifeEvent = true, StaggerSoundEvent = true,
		SwoonEvent = true, QTEFeedback = true, QTEInput = true, QTEInputMethod = true, QTEResult = true, QTEStrength = true, landmineHit = true,
		BarnacleFireHit = true, VoraxBileRemote = true, ParasiteEffect = true, PoisonVignetteEvent = true, FlashbangVFX = true, C4_PlantRequest = true,
		C4_ExplodeFX = true, Landmine_PlantRequest = true, HealRequest = true, HealTargetRequest = true, TakeDogtagEvent = true, TauntEvent = true,
		AxeBreachCinematic = true, ViralFistsKeyPressEvent = true, CoughSound = true, PlayerDiedByLookingServer = true, DoorBashShake = true,
		UpdateAimingState = true, ToggleNVG = true, AutoDisableNVG = true, ChemLightSwitch = true, TrackerUse2Request = true,
		TrackerHighlightRequest = true, BTRDazzleEvent = true, SpectateEvent = true, FastRespawnRequest = true, EmotionUpdate = true }
	E.MISSION = { NuclearAnnouncement = true, MissileLook = true, GameEndsHere = true, PostGameEventMessage = true, Alone = true,
		CmdrAnnounce = true, CandyMessage = true, BadgeAwardRequest = true, GlobalSoundEvent = true, BTRAudioEvent = true, DealmakerEvent = true,
		EnemyDiscovered = true, InformantData = true, TriggerInformant = true, CodexDocFound = true, CodexDocToast = true, ClassSelect = true,
		SquadmateDied = true, NSShowRetryUI = true, NSRetryChoice = true, JoinRecoveryRequest = true, TutorialEntry = true, SendEarnedRanks = true }
	-- (too many to keep every one: counted only)
	E.NOISY = { BTRMotionSnapshot = true, ["cam/mouse"] = true, PlaySound3D = true, NVGBillboardState = true, UpdateAimingState = false }
	function U.group(nm, re)
		if E.COMBAT[nm] then return "combat" end
		if E.MISSION[nm] then return "mission" end
		if string.find(nm, "Quest") or string.find(nm, "Dialogue") or string.find(nm, "Codex") or string.find(nm, "Teleport") then return "mission" end
		if string.find(string.lower(nm), "qte") or string.find(string.lower(nm), "execut") or string.find(string.lower(nm), "parry")
			or string.find(string.lower(nm), "bash") or string.find(string.lower(nm), "stagger") or string.find(string.lower(nm), "grab") then return "combat" end
		if re and re.Name == "__listener" then return "gun" end
		return nil
	end

	-------------------------------------------------------------------------------------------------- the server's effects ("create")
	E.FXKINDS = { tracer = true, bulletTracer = true, magout = true, blood = true, bloodHole = true, meleeImpact = true, axeExecutionImpact = true,
		particle = true, sound = true, removesounds = true, glass = true, botChat = true }
	function U.create(a)
		local kind = tostring(a[1])
		U.inc(E.fxCount, kind)
		local t = U.T()
		if kind == "tracer" or kind == "bulletTracer" then
			-- (whose: a tool in the args, or the nearest character to the first position)
			local tool, from, to
			for i = 2, a.n do
				local v = a[i]
				if typeof(v) == "Instance" and v:IsA("Tool") and not tool then tool = v end
				if typeof(v) == "Vector3" then if not from then from = v elseif not to then to = v end end
				if typeof(v) == "CFrame" and not from then from = v.Position end
			end
			local owner = tool and U.charOf(tool.Parent) or nil
			local who = owner and U.who(owner) or "?"
			local key = (tool and tool.Name or "?") .. " · " .. who
			local W = E.shots[key]
			if not W then
				W = { key = key, n = 0, gaps = {}, dist = {}, last = nil }
				E.shots[key] = W
				E.shotOrder[#E.shotOrder + 1] = key
			end
			W.n = W.n + 1
			if W.last then W.gaps[#W.gaps + 1] = rd(now() - W.last, 3) end
			W.last = now()
			if from and to then W.dist[#W.dist + 1] = rd((to - from).Magnitude, 1) end
			if who == "you" then E.lastMyShot = { t = now(), tool = tool and tool.Name or "?" } end
			U.cap(E.tracers, { t, kind, who, tool and tool.Name or "?", U.v3(from), U.v3(to), U.args(a, a.n, 700) }, 30000)
		elseif kind == "magout" then
			U.cap(E.gunEv, { t, "magout (server)", U.args(a, a.n, 600) }, 30000)
		elseif kind == "meleeImpact" or kind == "axeExecutionImpact" then
			U.cap(E.combat, { t, "server fx", kind, U.args(a, a.n, 600) }, 60000)
			E.lastMelee = { t = now(), kind = kind }
		elseif kind == "blood" or kind == "bloodHole" or kind == "glass" or kind == "particle" then
			if (E.fxCount[kind] or 0) <= 400 then U.cap(E.fxRows, { t, kind, U.args(a, a.n, 500) }, 6000) end
		elseif kind == "botChat" then
			U.cap(E.mission, { t, "botChat", U.args(a, a.n, 600) }, 60000)
		elseif kind == "sound" then
			if (E.fxCount.sound or 0) <= 1500 then U.cap(E.fxRows, { t, "sound", U.args(a, a.n, 300) }, 6000) end
		else
			U.cap(E.fxRows, { t, kind, U.args(a, a.n, 500) }, 6000)
		end
	end

	-------------------------------------------------------------------------------------------------- remotes
	function U.recv(re, a)
		if not E.on then return end
		local nm = U.nameOf(re)
		U.inc(E.inCount, nm)
		if nm == "create" then pcall(U.create, a) return end
		if E.NOISY[nm] then return end
		local grp = U.group(nm, re)
		local t = U.T()
		if grp == "combat" then
			U.cap(E.combat, { t, "⇠", nm, U.args(a, a.n) }, 60000)
			E.lastIn = { t = now(), name = nm }
		elseif grp == "mission" then
			U.cap(E.mission, { t, "⇠", nm, U.args(a, a.n) }, 60000)
		elseif grp == "gun" then
			U.cap(E.gunEv, { t, "⇠", (re.Parent and re.Parent.Name or "?") .. ".__listener", U.args(a, a.n) }, 30000)
		else
			E.lastIn = { t = now(), name = nm }
		end
	end
	function E.hk(kind, inst, a3, a4)
		if not E.on or typeof(inst) ~= "Instance" then return end
		if kind ~= "Out" then return end
		local nm = U.nameOf(inst)
		local a = type(a3) == "table" and a3 or { n = 0 }
		U.inc(E.outCount, nm)
		if E.NOISY[nm] then return end
		local grp = U.group(nm, inst)
		local t = U.T()
		if grp == "gun" or (inst.Parent and inst.Parent:IsA("Tool")) then
			local tool = inst.Parent
			U.cap(E.gunEv, { t, "⇢", (tool and tool.Name or "?") .. "." .. inst.Name, U.args(a, a.n or #a), tostring(a4 or "") }, 30000)
			-- (a shot: for the recoil marks on the viewmodel samples)
			local first = string.lower(tostring(a[1] or ""))
			if string.find(first, "fire") or string.find(first, "shoot") or string.find(first, "shot") then
				E.myShotAt = now()
				U.cap(E.myShots, { t, tool and tool.Name or "?", U.args(a, a.n or #a, 400) }, 20000)
			end
		elseif grp == "combat" then
			U.cap(E.combat, { t, "⇢", nm, U.args(a, a.n or #a), tostring(a4 or "") }, 60000)
		elseif grp == "mission" then
			U.cap(E.mission, { t, "⇢", nm, U.args(a, a.n or #a), tostring(a4 or "") }, 60000)
		end
	end
	function U.hookRemote(re)
		if E.hooked[re] then return end
		if not (re:IsA("RemoteEvent") or re:IsA("UnreliableRemoteEvent")) then return end
		E.hooked[re] = true
		E.conns[#E.conns + 1] = re.OnClientEvent:Connect(function(...) pcall(U.recv, re, table.pack(...)) end)
	end
	function U.hookAll(root)
		for _, d in root:GetDescendants() do
			if d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") then pcall(U.hookRemote, d) end
		end
	end

	-------------------------------------------------------------------------------------------------- guns
	-- (each gun once: its settings - the runtime "Client" module's upvalues - attributes, values, what's in it)
	function U.gunSettings(tool)
		local G = E.guns[tool.Name]
		if G and G.settings then return end
		local mod = tool:FindFirstChild("Client")
		if not (mod and mod:IsA("ModuleScript")) then return end
		local okR, f = pcall(require, mod)
		local out = {}
		if okR and type(f) == "function" then
			local gup = (debug and debug.getupvalues) or getupvalues
			if type(gup) == "function" then
				local okU, ups = pcall(gup, f)
				if okU and type(ups) == "table" then
					for k, v in pairs(ups) do
						if type(v) == "table" then
							out[#out + 1] = "[" .. tostring(k) .. "] = " .. U.full(v, 0)
						elseif type(v) ~= "function" then
							out[#out + 1] = "[" .. tostring(k) .. "] = " .. U.one(v)
						end
					end
				end
			end
			-- (the inner functions' upvalues too - the settings are often one level in)
			local gpr = (debug and debug.getprotos) or getprotos
			if type(gpr) == "function" and type(gup) == "function" then
				local okP, protos = pcall(gpr, f)
				if okP and type(protos) == "table" then out[#out + 1] = "-- " .. #protos .. " inner functions" end
			end
		elseif okR then
			out[#out + 1] = U.full(f, 0)
		else
			out[#out + 1] = "-- require failed: " .. tostring(f)
		end
		G = G or E.guns[tool.Name]
		if G then G.settings = table.concat(out, ",\n") end
	end
	function U.gun(tool)
		if not tool:IsA("Tool") then return end
		local G = E.guns[tool.Name]
		if not G then
			local vals = {}
			for _, d in tool:GetDescendants() do
				if d:IsA("ValueBase") then vals[#vals + 1] = sp(d, 3) .. " = " .. U.one(d.Value) end
				if #vals > 80 then break end
			end
			local kids = {}
			for _, c in tool:GetChildren() do kids[#kids + 1] = c.Name .. " [" .. c.ClassName .. "]" end
			G = { name = tool.Name, attrs = U.full(tool:GetAttributes(), 0), values = vals, kids = table.concat(kids, ", "), attrLog = {}, vm = nil, vmSamples = {} }
			E.guns[tool.Name] = G
			E.gunOrder[#E.gunOrder + 1] = tool.Name
		end
		if E.toolSeen[tool] then return end
		E.toolSeen[tool] = true
		-- (its own remote, both ways)
		local lst = tool:FindFirstChild("__listener")
		if lst then pcall(U.hookRemote, lst) end
		E.conns[#E.conns + 1] = tool.ChildAdded:Connect(function(c)
			if c.Name == "__listener" then pcall(U.hookRemote, c) end
			if c.Name == "Client" then task.delay(0.5, function() if E.on then pcall(U.gunSettings, tool) end end) end
		end)
		task.delay(0.5, function() if E.on then pcall(U.gunSettings, tool) end end)
		-- (ammo and the rest: attributes and values changing)
		E.conns[#E.conns + 1] = tool.AttributeChanged:Connect(function(k)
			if E.on then U.cap(G.attrLog, { U.T(), k, U.one(tool:GetAttribute(k)) }, 3000) end
		end)
		for _, d in tool:GetDescendants() do
			if d:IsA("ValueBase") then
				E.conns[#E.conns + 1] = d.Changed:Connect(function()
					if E.on then U.cap(G.attrLog, { U.T(), d.Name, U.one(d.Value) }, 3000) end
				end)
			end
		end
		E.conns[#E.conns + 1] = tool.Equipped:Connect(function()
			if E.on then
				E.equipped = tool
				U.cap(E.gunEv, { U.T(), "equipped", tool.Name }, 30000)
			end
		end)
		E.conns[#E.conns + 1] = tool.Unequipped:Connect(function()
			if E.on then
				if E.equipped == tool then E.equipped = nil end
				U.cap(E.gunEv, { U.T(), "unequipped", tool.Name }, 30000)
			end
		end)
		if tool.Parent == LP.Character then E.equipped = tool end
	end
	function U.watchHolder(h)
		if not h then return end
		for _, t in h:GetChildren() do if t:IsA("Tool") then pcall(U.gun, t) end end
		E.conns[#E.conns + 1] = h.ChildAdded:Connect(function(t) if t:IsA("Tool") then task.defer(function() pcall(U.gun, t) end) end end)
	end
	-- (your viewmodel: a model in the camera while armed)
	function U.viewmodel()
		local cam = workspace.CurrentCamera
		if not cam then return nil end
		for _, c in cam:GetChildren() do
			if c:IsA("Model") and (c:FindFirstChildWhichIsA("BasePart", true)) then return c end
		end
		return nil
	end
	function U.vmStep()
		local tool = E.equipped
		if not tool then return end
		local G = E.guns[tool.Name]
		local cam = workspace.CurrentCamera
		local vm = U.viewmodel()
		if not (G and cam and vm) then return end
		if not G.vm then
			local ok, tree = pcall(X.snap, vm, { n = C.TreeNodes - 2500 })
			G.vm = ok and tree or nil
			G.vmName = vm.Name
		end
		local okP, piv = pcall(function() return vm:GetPivot() end)
		if not okP then return end
		local rel = cam.CFrame:ToObjectSpace(piv)
		local since = E.myShotAt and rd(now() - E.myShotAt, 3) or nil
		U.cap(G.vmSamples, { U.T(), U.cfs(rel), fn(cam.FieldOfView, 2), (since and since < 0.6) and since or nil }, 6000)
	end

	-------------------------------------------------------------------------------------------------- everyone in workspace.Characters
	function U.isChar(m) return m:IsA("Model") and U.hum(m) ~= nil end
	function U.npc(m)
		if E.npcs[m] or not U.isChar(m) then return end
		local isP = P:GetPlayerFromCharacter(m) ~= nil
		local H = U.hum(m)
		local N = { m = m, who = U.who(m), kind = isP and "player" or U.kind(m), born = now(), conns = {}, last = nil, anims = {}, hits = {} }
		E.npcs[m] = N
		E.npcOrder[#E.npcOrder + 1] = N
		local K = E.kinds[N.kind]
		if not K and not isP then
			local vals = {}
			for _, c in m:GetChildren() do if c:IsA("ValueBase") then vals[#vals + 1] = c.Name .. " = " .. U.one(c.Value) end end
			local scripts = {}
			for _, c in m:GetChildren() do if c:IsA("LuaSourceContainer") then scripts[#scripts + 1] = c.Name end end
			K = { kind = N.kind, n = 0, maxHp = H.MaxHealth, walk = H.WalkSpeed, vals = table.concat(vals, ", "), scripts = table.concat(scripts, ", "),
				attrs = U.full(m:GetAttributes(), 0), anims = {}, animOrder = {}, speeds = {}, deaths = {}, lives = {}, model = nil }
			E.kinds[N.kind] = K
			E.kindOrder[#E.kindOrder + 1] = N.kind
			-- (its model, once, a moment in - fully dressed)
			task.delay(1, function()
				if E.on and m.Parent and not K.model then
					local ok, tree = pcall(X.snap, m, { n = C.TreeNodes - 2500 })
					K.model = ok and tree or nil
				end
			end)
		end
		if K then K.n = K.n + 1 end
		local function c(sig, f) N.conns[#N.conns + 1] = sig:Connect(f) end
		local lastHp = H.Health
		c(H.HealthChanged, function(hp)
			if not E.on then return end
			local d = lastHp - hp
			lastHp = hp
			if d <= 0 then return end
			local t = U.T()
			if m == LP.Character then
				pcall(U.hurtMe, d, hp)
				return
			end
			-- (what hit it: your last tracer / melee just before)
			local by
			if E.lastMyShot and now() - E.lastMyShot.t < 0.35 then by = "your " .. E.lastMyShot.tool end
			if E.lastMelee and now() - E.lastMelee.t < 0.35 then by = (by and (by .. " / ") or "") .. E.lastMelee.kind end
			U.cap(N.hits, { t, rd(d, 2), rd(hp, 1), by }, 200)
			if by and string.find(by, "your ") then
				U.cap(E.myDamage, { t, E.lastMyShot.tool, N.who, rd(d, 2), rd(hp, 1), rd(U.dist(m, LP.Character), 1) }, 20000)
			end
			if hp <= 0 then
				local life = rd(now() - N.born, 2)
				U.cap(E.deaths, { t, N.who, N.kind, life, by or "?" }, 20000)
				if K then K.deaths[#K.deaths + 1] = by or "?" K.lives[#K.lives + 1] = life end
			end
		end)
		c(H:GetPropertyChangedSignal("WalkSpeed"), function()
			if E.on and not isP then U.cap(E.npcEv, { U.T(), N.who, "WalkSpeed", fn(H.WalkSpeed, 2) }, 40000) end
		end)
		for _, v in m:GetChildren() do
			if v:IsA("ValueBase") then
				c(v.Changed, function()
					if E.on then U.cap(m == LP.Character and E.me or E.npcEv, { U.T(), N.who, v.Name, U.one(v.Value) }, 40000) end
				end)
			end
		end
		c(m.AttributeChanged, function(k)
			if E.on then U.cap(m == LP.Character and E.me or E.npcEv, { U.T(), N.who, "attr " .. k, U.one(m:GetAttribute(k)) }, 40000) end
		end)
		local an = H:FindFirstChildOfClass("Animator")
		local function onTrack(tr)
			if not E.on then return end
			local id = aid(tr.Animation and tr.Animation.AnimationId) or "?"
			local nm = tr.Animation and tr.Animation.Name or tr.Name
			local pr = tr.Priority and tr.Priority.Name or "?"
			N.last = { t0 = now(), name = nm, id = id, prio = pr }
			if K then
				local key = nm .. " (" .. id .. ")"
				local A = K.anims[key]
				if not A then
					A = { key = key, n = 0, len = tr.Length, prio = pr, looped = tr.Looped }
					K.anims[key] = A
					K.animOrder[#K.animOrder + 1] = key
				end
				A.n = A.n + 1
				if (A.len or 0) <= 0 then A.len = tr.Length end
			end
			if m == LP.Character then
				U.cap(E.myAnims, { U.T(), nm, id, pr, fn(tr.Length, 3) }, 20000)
			elseif tr.Priority and tr.Priority.Value >= Enum.AnimationPriority.Action.Value then
				U.cap(E.npcEv, { U.T(), N.who, "▶ " .. nm, id, pr, fn(tr.Length, 3), rd(U.dist(m, LP.Character), 1) }, 40000)
			end
		end
		if an then c(an.AnimationPlayed, onTrack) else c(H.AnimationPlayed, onTrack) end
		c(m.AncestryChanged, function()
			if not m.Parent then
				for _, x in N.conns do pcall(function() x:Disconnect() end) end
				N.gone = U.T()
				E.npcs[m] = nil
			end
		end)
	end
	function U.dist(a, b)
		local ra, rb = U.root(a), U.root(b)
		if not (ra and rb) then return math.huge end
		return (ra.Position - rb.Position).Magnitude
	end
	-- (you were hurt: by whom, the attack's wind-up)
	function U.hurtMe(d, hp)
		local me = LP.Character
		local best, bd
		for m, N in E.npcs do
			if m ~= me and N.kind ~= "player" and m.Parent then
				local dd = U.dist(m, me)
				if dd < 14 and (not bd or dd < bd) then best, bd = N, dd end
			end
		end
		local row = { U.T(), "hurt", rd(d, 2), rd(hp, 1) }
		if best then
			row[#row + 1] = best.who
			row[#row + 1] = rd(bd, 2)
			if best.last and now() - best.last.t0 < 3 then
				row[#row + 1] = best.last.name
				row[#row + 1] = rd(now() - best.last.t0, 3) -- (the anim's start → the damage: the wind-up)
				local K = E.kinds[best.kind]
				if K then
					K.hitsOnYou = K.hitsOnYou or {}
					U.cap(K.hitsOnYou, { best.last.name, rd(now() - best.last.t0, 3), rd(d, 2), rd(bd, 2) }, 400)
				end
			end
		end
		if E.lastIn and now() - E.lastIn.t < 0.3 then row[#row + 1] = "with " .. E.lastIn.name end
		U.cap(E.combat, row, 60000)
	end
	function U.speedStep()
		for m, N in E.npcs do
			if N.kind ~= "player" and m.Parent then
				local r = U.root(m)
				local K = E.kinds[N.kind]
				if r and K and #K.speeds < 600 then
					local v = (r.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
					if v > 0.5 then K.speeds[#K.speeds + 1] = rd(v, 1) end
				end
			end
		end
	end

	-------------------------------------------------------------------------------------------------- you
	function U.me(ch)
		if not ch then return end
		pcall(U.npc, ch)
		for _, fol in { "CharacterStates", "GlobalStates", "Values" } do
			local F = ch:FindFirstChild(fol) or ch:WaitForChild(fol, 5)
			if F then
				local function watch(v)
					if v:IsA("ValueBase") then
						E.conns[#E.conns + 1] = v.Changed:Connect(function()
							if E.on then U.cap(E.me, { U.T(), fol .. "." .. v.Name, U.one(v.Value) }, 40000) end
						end)
					end
				end
				for _, v in F:GetDescendants() do watch(v) end
				E.conns[#E.conns + 1] = F.DescendantAdded:Connect(function(v)
					watch(v)
					if E.on then U.cap(E.me, { U.T(), fol .. " +", v.Name, v:IsA("ValueBase") and U.one(v.Value) or v.ClassName }, 40000) end
				end)
			end
		end
		U.watchHolder(ch)
	end

	-------------------------------------------------------------------------------------------------- the mission
	function U.mission()
		local gf = REP:FindFirstChild("GameFlags")
		if gf then
			for _, v in gf:GetChildren() do
				if v:IsA("ValueBase") then
					U.cap(E.flags0, { v.Name, U.one(v.Value) }, 2000)
					E.conns[#E.conns + 1] = v.Changed:Connect(function()
						if E.on then U.cap(E.mission, { U.T(), "flag", v.Name, U.one(v.Value) }, 60000) end
					end)
				end
			end
			E.conns[#E.conns + 1] = gf.ChildAdded:Connect(function(v)
				if E.on and v:IsA("ValueBase") then U.cap(E.mission, { U.T(), "flag +", v.Name, U.one(v.Value) }, 60000) end
			end)
		end
		for _, n in { "ActiveRadarObjectives", "ActiveMinimapWaypoints", "ActiveRadarGlowsticks" } do
			local F = REP:FindFirstChild(n)
			if F then
				for _, c in F:GetChildren() do U.cap(E.mission, { 0, n .. " (at start)", c.Name, c.ClassName }, 60000) end
				E.conns[#E.conns + 1] = F.ChildAdded:Connect(function(c) if E.on then U.cap(E.mission, { U.T(), n .. " +", c.Name, c.ClassName }, 60000) end end)
				E.conns[#E.conns + 1] = F.ChildRemoved:Connect(function(c) if E.on then U.cap(E.mission, { U.T(), n .. " -", c.Name }, 60000) end end)
			end
		end
		for _, root in { REP, workspace } do
			for k, v in root:GetAttributes() do U.cap(E.mission, { 0, root.Name .. " attr (at start)", k, U.one(v) }, 60000) end
			E.conns[#E.conns + 1] = root.AttributeChanged:Connect(function(k)
				if E.on then U.cap(E.mission, { U.T(), root.Name .. " attr", k, U.one(root:GetAttribute(k)) }, 60000) end
			end)
		end
		-- (the theme / alarm sounds kept at the top of the workspace)
		for _, s in workspace:GetChildren() do
			if s:IsA("Sound") then
				E.conns[#E.conns + 1] = s.Played:Connect(function()
					if E.on then U.cap(E.mission, { U.T(), "sound", s.Name, aid(s.SoundId) or "?", fn(s.Volume, 2), s.Looped and "looped" or "" }, 60000) end
				end)
				E.conns[#E.conns + 1] = s.Stopped:Connect(function()
					if E.on then U.cap(E.mission, { U.T(), "sound stopped", s.Name }, 60000) end
				end)
			end
		end
		-- (every class's loadout)
		for _, top in { "ClassModels", "RAIDClasses" } do
			local F = REP:FindFirstChild(top)
			if F then
				for _, d in F:GetDescendants() do
					if d.Name == "Tools" and d:IsA("Folder") and d.Parent and not string.find(sp(d, 6), "DEV") then
						local t = {}
						for _, x in d:GetChildren() do t[#t + 1] = x.Name end
						U.cap(E.loadouts, { sp(d.Parent, 3), table.concat(t, ", ") }, 400)
					end
				end
			end
		end
	end

	-------------------------------------------------------------------------------------------------- start / stop
	function E.start()
		if E.on then return end
		E.on, E.t0, E.when = true, now(), os.date("%Y-%m-%d %H:%M:%S")
		E.conns, E.hooked, E.toolSeen = {}, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
		E.inCount, E.outCount, E.fxCount = {}, {}, {}
		E.combat, E.mission, E.gunEv, E.tracers, E.fxRows, E.myShots, E.myDamage = {}, {}, {}, {}, {}, {}, {}
		E.shots, E.shotOrder, E.guns, E.gunOrder = {}, {}, {}, {}
		E.npcs, E.npcOrder, E.kinds, E.kindOrder, E.npcEv, E.deaths = setmetatable({}, { __mode = "k" }), {}, {}, {}, {}, {}
		E.me, E.myAnims, E.flags0, E.loadouts, E.path = {}, {}, {}, {}, {}
		E.equipped, E.lastMyShot, E.lastMelee, E.lastIn, E.myShotAt = nil, nil, nil, nil, nil
		-- remotes: every one in ReplicatedStorage (the Communication ones named by the session's Network reading)
		pcall(U.hookAll, REP)
		E.conns[#E.conns + 1] = REP.DescendantAdded:Connect(function(d)
			if E.on and (d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent")) then task.defer(function() pcall(U.hookRemote, d) end) end
		end)
		-- everyone
		local chars = workspace:FindFirstChild("Characters")
		if chars then
			for _, m in chars:GetChildren() do pcall(U.npc, m) end
			E.conns[#E.conns + 1] = chars.ChildAdded:Connect(function(m) task.delay(0.2, function() if E.on then pcall(U.npc, m) end end) end)
		end
		-- you, your guns
		task.spawn(function() pcall(U.me, LP.Character) end)
		E.conns[#E.conns + 1] = LP.CharacterAdded:Connect(function(ch) task.delay(0.5, function() if E.on then pcall(U.me, ch) end end) end)
		task.spawn(function() U.watchHolder(LP:FindFirstChildOfClass("Backpack") or LP:WaitForChild("Backpack", 10)) end)
		for k, v in LP:GetAttributes() do U.cap(E.me, { 0, "player attr (at start)", k, U.one(v) }, 40000) end
		E.conns[#E.conns + 1] = LP.AttributeChanged:Connect(function(k)
			if E.on then U.cap(E.me, { U.T(), "player attr", k, U.one(LP:GetAttribute(k)) }, 40000) end
		end)
		-- the mission
		pcall(U.mission)
		-- (20/s: the viewmodel; 2/s: speeds; 1/s: where you are)
		local acc, acc2, acc3 = 0, 0, 0
		E.conns[#E.conns + 1] = RS.RenderStepped:Connect(function(dt)
			if not E.on then return end
			acc, acc2, acc3 = acc + dt, acc2 + dt, acc3 + dt
			if acc >= 0.05 then acc = 0 pcall(U.vmStep) end
			if acc2 >= 0.5 then acc2 = 0 pcall(U.speedStep) end
			if acc3 >= 1 then
				acc3 = 0
				local r = U.root(LP.Character)
				local H = U.hum(LP.Character)
				if r then U.cap(E.path, { U.T(), U.v3(r.Position), H and rd(H.Health, 1) or nil, E.equipped and E.equipped.Name or nil }, 20000) end
			end
		end)
	end
	function E.stop()
		if not E.on then return end
		E.on = false
		for _, c in E.conns do pcall(function() c:Disconnect() end) end
		for _, N in E.npcOrder do for _, c in N.conns do pcall(function() c:Disconnect() end) end end
		E.conns = {}
	end

	-------------------------------------------------------------------------------------------------- write-ups
	local function head(a, what)
		a("-- MoveLogger 3.47 · Examination session (advanced) · " .. what .. " · " .. tostring(E.when) .. " · " .. fn(now() - (E.t0 or now()), 0) .. "s · place " .. tostring(game.PlaceId))
		a("-- (first numbers = seconds from the session start)")
	end
	local function row(e)
		local x = {}
		for i = 1, #e do
			local v = e[i]
			x[i] = type(v) == "string" and qs(v) or (type(v) == "number" and fn(v, 3)) or tostring(v)
		end
		return "{ " .. table.concat(x, ", ") .. " }"
	end
	local function stat(list)
		if not list or #list == 0 then return "nil" end
		local mn, mx, sum = math.huge, -math.huge, 0
		for _, x in list do mn = math.min(mn, x) mx = math.max(mx, x) sum = sum + x end
		return string.format("{ Min = %s, Avg = %s, Max = %s, N = %d }", fn(mn, 3), fn(sum / #list, 3), fn(mx, 3), #list)
	end
	local function cnt(t)
		local o = {}
		for k, n in pairs(t or {}) do o[#o + 1] = { k, n } end
		table.sort(o, function(x, y) return x[2] > y[2] end)
		local s = {}
		for i, p in o do if i > 300 then break end s[#s + 1] = "[" .. qs(p[1]) .. "] = " .. p[2] end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	local function rows(a, name, list, ind)
		ind = ind or "\t"
		a(ind .. name .. " = {")
		for _, e in list do a(ind .. "\t" .. row(e) .. ",") end
		a(ind .. "},")
	end
	function E.gunsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "guns")
		a("-- Guns = each gun you held: Settings (its Client module's upvalues - the gun's own tables, written out), Attributes, Values,")
		a("--   Children, AttrLog (attributes / values changing: ammo, modes...), Viewmodel (the model in the camera, a builder, once) and")
		a("--   ViewmodelSamples { t, viewmodel from camera {x,y,z | rx,ry,rz°}, FOV, seconds since your last shot (if < 0.6) } 20/s -")
		a("--   the sway, the recoil after each shot (rows with the last number), ADS (FOV dropping, the model moving to centre).")
		a("-- Shots = every tracer the server sent, by gun and shooter: N, Gaps (seconds between shots = the real fire rate; 60 / gap = RPM),")
		a("--   Distance. Tracers = each one { t, kind, who, gun, from, to, all its args }. GunTraffic = each gun's __listener both ways, equips,")
		a("--   the server's magout. YourShots = what you sent that fired. YourDamage = { t, gun, whom, damage, health left, distance } - a")
		a("--   health drop on someone right after your tracer.")
		a("return {")
		a("\tGuns = {")
		for _, nm in E.gunOrder do
			local G = E.guns[nm]
			a("\t\t[" .. qs(nm) .. "] = {")
			a("\t\t\tSettings = {")
			a(G.settings or "\t\t\t\t-- (not read: the Client module wasn't there, or the executor has no debug.getupvalues)")
			a("\t\t\t},")
			a("\t\t\tAttributes = " .. tostring(G.attrs) .. ",")
			a("\t\t\tValues = { " .. table.concat((function() local o = {} for _, v in G.values do o[#o + 1] = qs(v) end return o end)(), ", ") .. " },")
			a("\t\t\tChildren = " .. qs(G.kids) .. ",")
			rows(a, "AttrLog", G.attrLog, "\t\t\t")
			a("\t\t\tViewmodel = " .. (G.vm and ("function() return " .. string.gsub(X.treeLua(G.vm, "\t\t\t"), "^%s+", "") .. " end") or "nil") .. ",")
			rows(a, "ViewmodelSamples", G.vmSamples, "\t\t\t")
			a("\t\t},")
		end
		a("\t},")
		a("\tShots = {")
		for _, k in E.shotOrder do
			local W = E.shots[k]
			local g = stat(W.gaps)
			a("\t\t[" .. qs(k) .. "] = { N = " .. W.n .. ", Gaps = " .. g .. ", Distance = " .. stat(W.dist) .. " },")
		end
		a("\t},")
		rows(a, "Tracers", E.tracers)
		rows(a, "GunTraffic", E.gunEv)
		rows(a, "YourShots", E.myShots)
		rows(a, "YourDamage", E.myDamage)
		a("}")
		return table.concat(L, "\n")
	end
	function E.enemiesText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "infected, soldiers, bosses")
		a("-- Kinds = each kind (the model's name without its number): how many, MaxHealth / WalkSpeed at first, its values, scripts,")
		a("--   attributes, Animations (name (id) → plays, length, priority, looped), Speeds (sampled while moving, 2/s), Lives (seconds")
		a("--   from appearing to dying), KilledBy, HitsOnYou { its animation, seconds from that animation's start to your health")
		a("--   dropping = the real wind-up, damage, distance }, Model (a builder, once).")
		a("-- Events = every NPC's action animations (▶ name, id, priority, length, distance from you), WalkSpeed / values / attributes")
		a("--   changing. Deaths = { t, who, kind, lived, killed by }. Hits = per NPC { t, damage, health left, by }.")
		a("return {")
		a("\tKinds = {")
		for _, k in E.kindOrder do
			local K = E.kinds[k]
			a("\t\t[" .. qs(k) .. "] = {")
			a("\t\t\tSeen = " .. K.n .. ", MaxHealth = " .. fn(K.maxHp, 1) .. ", WalkSpeed = " .. fn(K.walk, 2) .. ",")
			a("\t\t\tValues = " .. qs(K.vals) .. ", Scripts = " .. qs(K.scripts) .. ", Attributes = " .. tostring(K.attrs) .. ",")
			a("\t\t\tAnimations = {")
			for _, ak in K.animOrder do
				local A = K.anims[ak]
				a("\t\t\t\t[" .. qs(ak) .. "] = { Plays = " .. A.n .. ", Length = " .. fn(A.len or 0, 3) .. ", Priority = " .. qs(A.prio) .. ", Looped = " .. tostring(A.looped) .. " },")
			end
			a("\t\t\t},")
			a("\t\t\tSpeeds = " .. stat(K.speeds) .. ", Lives = " .. stat(K.lives) .. ",")
			local kb = {}
			for _, b in K.deaths do kb[b] = (kb[b] or 0) + 1 end
			a("\t\t\tKilledBy = " .. cnt(kb) .. ",")
			rows(a, "HitsOnYou", K.hitsOnYou or {}, "\t\t\t")
			a("\t\t\tModel = " .. (K.model and ("function() return " .. string.gsub(X.treeLua(K.model, "\t\t\t"), "^%s+", "") .. " end") or "nil") .. ",")
			a("\t\t},")
		end
		a("\t},")
		rows(a, "Events", E.npcEv)
		rows(a, "Deaths", E.deaths)
		a("\tHits = {")
		for i, N in E.npcOrder do
			if #N.hits > 0 then
				a("\t\t[" .. qs(N.who .. " #" .. tostring(i)) .. "] = {")
				for _, e in N.hits do a("\t\t\t" .. row(e) .. ",") end
				a("\t\t},")
			end
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function E.combatText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "your fight")
		a("-- Combat = in order: combat remotes both ways (⇢ you sent, ⇠ the server: parry, bash, punch, executions, neck snaps, QTE,")
		a("--   stagger, flashbang, C4, landmines, heals, infection / poison...), the server's melee impacts, and every time you were")
		a("--   hurt { t, \"hurt\", damage, health left, nearest NPC, distance, its animation, seconds since it started, the remote with it }.")
		a("-- You = your character's state folders (CharacterStates / GlobalStates / Values), values and attributes, your player's")
		a("--   attributes, changing. YourAnimations = every animation on you { t, name, id, priority, length }.")
		a("return {")
		rows(a, "Combat", E.combat)
		rows(a, "You", E.me)
		rows(a, "YourAnimations", E.myAnims)
		a("\tReceived = " .. cnt(E.inCount) .. ",")
		a("\tSent = " .. cnt(E.outCount) .. ",")
		a("\tServerEffects = " .. cnt(E.fxCount) .. ",")
		rows(a, "EffectSamples", E.fxRows)
		a("}")
		return table.concat(L, "\n")
	end
	function E.missionText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "the mission")
		a("-- FlagsAtStart = every GameFlag. Mission = in order: flags changing, objectives / waypoints / glowsticks on the radar coming and")
		a("--   going, ReplicatedStorage / workspace attributes, the theme / alarm sounds playing and stopping, mission remotes both ways")
		a("--   (announcements, dialogue, quests, codex, post-game...), the server's bot chat. Path = where you were, 1/s { t, position,")
		a("--   health, gun }. Loadouts = every class's tools.")
		a("return {")
		rows(a, "FlagsAtStart", E.flags0)
		rows(a, "Mission", E.mission)
		rows(a, "Path", E.path)
		rows(a, "Loadouts", E.loadouts)
		a("}")
		return table.concat(L, "\n")
	end
	function E.save(tag, note)
		if not E.t0 then return end
		for _, f in { { tag .. "_guns.txt", E.gunsText }, { tag .. "_enemies.txt", E.enemiesText }, { tag .. "_combat.txt", E.combatText }, { tag .. "_mission.txt", E.missionText } } do
			local ok, txt = X.build(f[2])
			if ok and txt then
				local okW, eW = pcall(writefile, f[1], txt)
				if not okW then note[#note + 1] = f[1] .. ": " .. tostring(eW) end
			else
				note[#note + 1] = f[1] .. ": " .. tostring(txt)
				pcall(writefile, (string.gsub(f[1], "%.txt$", "_error.txt")), "-- the write-up failed: " .. tostring(txt))
			end
		end
	end
end

-- TRENCH ADAPTER + ADVANCED SESSION (3.44) ----------------------------------------------------------------------------
-- Trench (WW1 squad shooter, PvE: soldiers, mutated / infected, exo-suits, bosses, tanks / zeppelins / turrets; missions,
-- defences, captures). How it's built, from its own client:
--   - guns and melee are the SPH kit: a Tool with an SPH_Weapon folder (its "WeaponStats" module = every stat of the gun:
--     fireRate, fireMode, muzzleVelocity, projectile, tracers, damage...; grenades carry "grenadeStats") and an Ammo folder
--     of values. Its traffic is BridgeNet: ONE remote, ReplicatedStorage.SPH_BridgeNetEvent, carrying batches of packets
--     { 2-byte id, args... } - the ids are named by the StringValues in ReplicatedStorage.AutoSerde (PlayerFire, Reload,
--     BulletHit, SwitchFireMode, PlayerChamber, MoveBolt, MagGrab, PlayerLean, PlayerDropGun, Grenade*, ReplicateFire /
--     ReplicateHit / ReplicateBolt / ReplicateSound from the server, SystemMessage, FallDamage, M6DStart / End...)
--   - the server's tracers (everyone's, NPCs' too): ReplicatedStorage.ShotTracerEvent (from, to, tool, flag); melee:
--     SPH_Assets(.Events).MeleeSwing / MeleeHit; kills: HitmarkerKill; your own hits: the HitmarkerLocal BindableEvent
--     (true = head); dodges: DodgeEvent; explosions near you: ExplosionRing
--   - enemies are Models with a Humanoid (anywhere in the workspace - NPCs folders, the map), told apart by attributes
--     (EnemyType, NOClass, Role, MutatedArchetype (or on its "AI" child), BossRig, HeavyKind, UB_Exo, EnemyAV, Carapaced,
--     IsProp...) - the game's own Modules.Combat.EnemyArmorConfig reads them (category: boss / vehicle / enemy; armour
--     level; deflect); many carry an "npcConfig" module (their settings)
-- With the session on (Record tab → Session, in Trench), on top of the generic one, four more files:
--   trench_guns.txt     every gun / melee / grenade you hold: its WeaponStats (or grenadeStats) written out, attributes,
--                       values (Ammo...), changes; every BridgeNet packet you sent / got for it, named; every shot (yours
--                       from PlayerFire, players' from ReplicateFire, everyone's from the server's tracers) by gun and
--                       shooter with the real gaps (fire rate) and distances; your hits (BulletHit + HitmarkerLocal: head or
--                       not) and the health they took; your viewmodel 20/s (sway, recoil after each shot, ADS FOV)
--   trench_enemies.txt  every enemy kind: category / armour (from the game's EnemyArmorConfig), attributes (its AI's too),
--                       its npcConfig written out, health / speed, its weapons, every animation it played, speeds,
--                       lives, what killed it, its shots (tracers from it: fire rate, range), its attacks on you (the
--                       wind-up from its animation's start to your health dropping), a builder of its model
--   trench_combat.txt   your fight: melee swings / hits, dodges, heals, abilities, grenades (throw / spawn / explode / smoke
--                       / fire), explosions near you, kill confirms, every time you were hurt and by what, your character's
--                       attributes / values (downed, bleeding, fractures, stance), your animations, every packet counted
--   trench_mission.txt  the run: ReplicatedStorage / workspace / player attributes, mission remotes (objectives, waves,
--                       captures, extraction, votes, summary, rewards), the map's top-level parts coming and going, the
--                       server's system messages, sounds at the top of the workspace, your path 1/s, your loadout
X.TRS = { on = false }
do
	local E = X.TRS
	local U = {}
	E.U = U
	-- (the gun in your hands: the one seen equipped, else whatever Tool your character holds)
	function U.eq()
		local ch = LP.Character
		local t = E.equipped
		if t and ch and t.Parent == ch then return t end
		t = ch and ch:FindFirstChildWhichIsA("Tool") or nil
		if t then
			E.equipped = t
			if not E.guns[t.Name] then pcall(U.gun, t) end
		end
		return t
	end
	function U.eqName() local t = U.eq() return t and t.Name or "?" end
	function U.T() return rd(now() - (E.t0 or now()), 3) end
	function U.cap(l, x, n) if #l < n then l[#l + 1] = x return true end return false end
	function U.one(v)
		local ok, s = pcall(ser, v)
		return ok and s or tostring(v)
	end
	function U.inc(t, k, n) t[k] = (t[k] or 0) + (n or 1) end
	function U.v3(v) return typeof(v) == "Vector3" and string.format("{%s,%s,%s}", fn(v.X, 2), fn(v.Y, 2), fn(v.Z, 2)) or "nil" end
	function U.cfs(cf)
		if typeof(cf) ~= "CFrame" then return "nil" end
		local rx, ry, rz = cf:ToOrientation()
		return string.format("{%s,%s,%s | %s,%s,%s}", fn(cf.X, 3), fn(cf.Y, 3), fn(cf.Z, 3), fn(math.deg(rx), 1), fn(math.deg(ry), 1), fn(math.deg(rz), 1))
	end
	function U.full(v, d)
		local ok, s = pcall(X.NBS.deep, v, d or 0)
		return ok and s or U.one(v)
	end
	function U.root(m) return m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Torso") or m:FindFirstChild("Head") or m:FindFirstChildWhichIsA("BasePart")) end
	function U.hum(m) return m and m:FindFirstChildOfClass("Humanoid") end
	function U.who(m)
		if typeof(m) ~= "Instance" then return nil end
		if m:IsA("Player") then return m == LP and "you" or m.Name end
		if not m:IsA("Model") then m = m:FindFirstAncestorWhichIsA("Model") or m end
		if m == LP.Character then return "you" end
		local pl = P:GetPlayerFromCharacter(m)
		if pl then return pl.Name end
		return "npc:" .. tostring(m.Name)
	end
	function U.charOf(i)
		local m = typeof(i) == "Instance" and (i:IsA("Model") and i or i:FindFirstAncestorWhichIsA("Model")) or nil
		while m do
			if (E.npcs and E.npcs[m]) or U.hum(m) or (U.isEnemy and U.isEnemy(m)) then return m end
			m = m.Parent and m.Parent:FindFirstAncestorWhichIsA("Model") or nil
		end
		return nil
	end
	-- (3.46) Trench's enemies: once the game makes them its own bodies they have no Humanoid - its attributes / tags say so
	E.ENEMY_ATTRS = { "TD2_Body", "TD2_HP", "MutatedArchetype", "EnemyType", "TD1_Bal", "EnemyAV", "NOClass", "BossRig", "HeavyKind", "UB_Exo", "Carapaced" }
	E.ENEMY_TAGS = { "NPC", "TD2_EnemyBody", "hostile", "TripmineEnemy", "Enemy" }
	function U.isEnemy(m)
		if typeof(m) ~= "Instance" or not m:IsA("Model") then return false end
		if U.hum(m) then return true end
		for _, k in E.ENEMY_ATTRS do if m:GetAttribute(k) ~= nil then return true end end
		local ok, tags = pcall(function() return m:GetTags() end)
		if ok then for _, tg in tags do for _, k in E.ENEMY_TAGS do if tg == k then return true end end end end
		local ai = m:FindFirstChild("AI")
		return ai ~= nil and ai:GetAttribute("MutatedArchetype") ~= nil
	end
	function U.args(a, n, lim)
		local o = {}
		for i = 1, (n or a.n or #a) do
			local v = a[i]
			if typeof(v) == "Instance" then
				local ch = U.charOf(v)
				if v:IsA("Player") then o[i] = "<player " .. v.Name .. ">"
				elseif v:IsA("Tool") then o[i] = "<tool " .. v.Name .. " of " .. tostring(U.who(v.Parent) or sp(v.Parent, 2)) .. ">"
				elseif ch and ch == v then o[i] = "<char " .. tostring(U.who(v)) .. ">"
				elseif ch then o[i] = "<" .. v.ClassName .. " " .. v.Name .. " of " .. tostring(U.who(ch)) .. ">"
				else o[i] = "<" .. v.ClassName .. " " .. sp(v, 4) .. ">" end
			elseif type(v) == "table" then
				o[i] = U.full(v, 0)
			else
				o[i] = U.one(v)
			end
		end
		return string.sub(table.concat(o, ", "), 1, lim or 1500)
	end

	-------------------------------------------------------------------------------------------------- BridgeNet (SPH)
	-- (the ids: ReplicatedStorage.AutoSerde - one StringValue per bridge, Name = the bridge, Value = its 2-byte id)
	function U.serde()
		local F = REP:FindFirstChild("AutoSerde")
		if not F then return end
		local function add(v) if v:IsA("StringValue") then E.ids[v.Value] = v.Name end end
		for _, v in F:GetChildren() do add(v) end
		E.conns[#E.conns + 1] = F.ChildAdded:Connect(add)
	end
	-- (which bridges are gun / combat / mission ones)
	E.B_GUN = { PlayerFire = true, ReplicateFire = true, Reload = true, PlayerChamber = true, MoveBolt = true, ReplicateBolt = true,
		RepBoltOpen = true, SwitchFireMode = true, SwitchWeapon = true, PlayerToggleAttachment = true, ReplicateToggleAttachment = true,
		MagGrab = true, ReplicateMagGrab = true, PlayerDropGun = true, BulletHit = true, ReplicateHit = true }
	E.B_COMBAT = { GrenadeCreateModel = true, GrenadeThrow = true, GrenadeSpawn = true, GrenadeRespond = true, GrenadeSounds = true,
		GrenadePower = true, LingeringFire = true, GrenadeExplode = true, GrenadeSmoke = true, FallDamage = true, PlayerLean = true,
		ReplicateLean = true, M6DStart = true, M6DEnd = true }
	E.B_MISSION = { SystemMessage = true }
	-- (too many to keep: counted only)
	E.B_NOISY = { BodyAnimRequest = true, BodyAnimCommand = true, ReplicateFootstep = true, ReplicateSound = true, PlaySound = true }
	function U.packets(list, dir)
		if type(list) ~= "table" then return end
		for _, pk in list do
			if type(pk) == "table" then
				local id = pk[1]
				local nm = (type(id) == "string" and E.ids[id]) or nil
				local args = { n = 0 }
				if nm then
					for i = 2, #pk do args[i - 1] = pk[i] end
					args.n = math.max(#pk - 1, 0)
				else
					-- (already unpacked by the game's own handler: the id gone - named by its first arg if that's an id)
					nm = "?"
					for i = 1, #pk do args[i] = pk[i] end
					args.n = #pk
				end
				for i = 1, args.n do if args[i] == "null" then args[i] = nil end end
				pcall(U.bridge, nm, args, dir)
			end
		end
	end
	function U.bridge(nm, a, dir)
		U.inc(dir == "⇢" and E.bOut or E.bIn, nm)
		local t = U.T()
		if nm == "PlayerFire" and dir == "⇢" then
			local tool = U.eq()
			local key = (tool and tool.Name or "?") .. " · you"
			U.shot(key, nil, nil)
			E.myShotAt = now()
			E.lastMyShot = { t = now(), tool = tool and tool.Name or "?" }
			U.cap(E.myShots, { t, tool and tool.Name or "?", U.args(a, a.n, 400) }, 20000)
			return
		end
		if nm == "ReplicateFire" and dir == "⇠" then
			local pl = a[1]
			local ch = typeof(pl) == "Instance" and pl:IsA("Player") and pl.Character or nil
			local tool = ch and ch:FindFirstChildWhichIsA("Tool") or nil
			local key = (tool and tool.Name or "?") .. " · " .. tostring(U.who(pl) or "?")
			U.shot(key, nil, nil)
			if (E.bIn[nm] or 0) <= 4000 then U.cap(E.gunEv, { t, "⇠ " .. nm, U.args(a, a.n, 300) }, 30000) end
			return
		end
		if E.B_NOISY[nm] then return end
		if nm == "BulletHit" and dir == "⇢" then
			-- (your hit: what, where - and the health it takes, matched by the target's health dropping)
			local tgt
			for i = 1, a.n do
				local v = a[i]
				if type(v) == "table" then
					for _, x in pairs(v) do if typeof(x) == "Instance" then tgt = tgt or U.charOf(x) end end
				elseif typeof(v) == "Instance" then tgt = tgt or U.charOf(v) end
			end
			E.lastHit = { t = now(), target = tgt, tool = U.eqName() }
			U.cap(E.myHits, { t, U.eqName(), tgt and U.who(tgt) or "?", U.args(a, a.n, 800) }, 20000)
			return
		end
		if E.B_GUN[nm] then
			U.cap(E.gunEv, { t, dir .. " " .. nm, U.eqName(), U.args(a, a.n, 800) }, 30000)
		elseif E.B_COMBAT[nm] or string.find(nm, "Grenade") then
			U.cap(E.combat, { t, dir .. " bridge", nm, U.args(a, a.n, 800) }, 60000)
		elseif E.B_MISSION[nm] then
			U.cap(E.mission, { t, dir .. " bridge", nm, U.args(a, a.n, 800) }, 60000)
		else
			U.cap(E.combat, { t, dir .. " bridge", nm, U.args(a, a.n, 600) }, 60000)
		end
	end
	-- (a shot by gun and shooter: the gaps = the real fire rate)
	function U.shot(key, from, to)
		local W = E.shots[key]
		if not W then
			W = { key = key, n = 0, gaps = {}, dist = {}, last = nil }
			E.shots[key] = W
			E.shotOrder[#E.shotOrder + 1] = key
		end
		W.n = W.n + 1
		if W.last then
			local g = now() - W.last
			if g < 5 then W.gaps[#W.gaps + 1] = rd(g, 3) end
		end
		W.last = now()
		if from and to then W.dist[#W.dist + 1] = rd((to - from).Magnitude, 1) end
		return W
	end

	-------------------------------------------------------------------------------------------------- remotes
	E.COMBAT_RE = { MeleeSwing = true, MeleeHit = true, DodgeEvent = true, AegisEvent = true, HitmarkerKill = true, DamageCounter = true,
		ExplosionRing = true, HealConsumable = true, SetCrouchState = true, SetForcedCrouch = true, ClassLookAim = true, TD2_ElemFX = true,
		FixBayonetRemote = true, PlayCharacterSound = true, ToggleSuppressor = true, EternalDecayEvent = true, UnequipTool = true,
		EquipTool = true, AutoEquipTool = true }
	E.MISSION_RE = { GetCityObjective = true, DeployManifest = true, TeleportToPlace = true, JoinQueue = true, QuestItemNotif = true,
		LobbyUpdated = true, LobbyArrivalResult = true, MissionsUpdated = true, GetDeploymentSummary = true, RTV_Launch = true,
		RTVMENU_Vote = true, ConvergeVoteAlert = true, WarSabotageAlert = true, CityCampaignAlert = true, LevelUp = true }
	E.NOISY = { SPH_BridgeNetEvent = true }
	function U.group(nm)
		if E.COMBAT_RE[nm] then return "combat" end
		if E.MISSION_RE[nm] then return "mission" end
		local l = string.lower(nm)
		for _, k in { "objective", "mission", "wave", "capture", "defen", "extract", "round", "vote", "deploy", "summary", "reward",
			"intel", "quest", "briefing", "cutscene", "dialog", "announce", "phase", "boss", "spawn", "timer", "countdown", "victory", "defeat", "teleport" } do
			if string.find(l, k, 1, true) then return "mission" end
		end
		for _, k in { "melee", "swing", "hit", "dodge", "parry", "block", "heal", "revive", "down", "bleed", "fracture", "ability", "skill",
			"grenade", "explos", "damage", "kill", "stun", "stagger", "knock", "ragdoll", "shield", "aegis", "bayonet", "charge", "class",
			"perk", "card", "tarot", "buff", "crouch", "prone", "lean", "sprint", "stance", "flash", "gas", "fire", "burn" } do
			if string.find(l, k, 1, true) then return "combat" end
		end
		return nil
	end
	function U.recv(re, a)
		if not E.on then return end
		local nm = re.Name
		U.inc(E.inCount, nm)
		if nm == "SPH_BridgeNetEvent" then pcall(U.packets, a[1], "⇠") return end
		local t = U.T()
		if nm == "ShotTracerEvent" then pcall(U.tracer, a) return end
		local grp = U.group(nm)
		if nm == "HitmarkerKill" then
			U.cap(E.combat, { t, "⇠", "HitmarkerKill (your kill)", U.args(a, a.n) }, 60000)
			U.cap(E.myKills, { t, U.eqName(), U.args(a, a.n, 400) }, 20000)
		elseif grp == "combat" then
			U.cap(E.combat, { t, "⇠", nm, U.args(a, a.n) }, 60000)
		elseif grp == "mission" then
			U.cap(E.mission, { t, "⇠", nm, U.args(a, a.n) }, 60000)
		elseif (E.inCount[nm] or 0) <= 200 then
			U.cap(E.other, { t, "⇠", nm, U.args(a, a.n, 600) }, 20000)
		end
		E.lastIn = { t = now(), name = nm }
	end
	function E.hk(kind, inst, a3, a4)
		if not E.on or typeof(inst) ~= "Instance" or kind ~= "Out" then return end
		local nm = inst.Name
		local a = type(a3) == "table" and a3 or { n = 0 }
		U.inc(E.outCount, nm)
		if nm == "SPH_BridgeNetEvent" then pcall(U.packets, a[1], "⇢") return end
		local grp = U.group(nm)
		local t = U.T()
		-- (your melee: what it hit - so the health it takes is put down to it)
		if nm == "MeleeHit" or nm == "MeleeSwing" then
			local target
			for i = 1, (a.n or #a) do if typeof(a[i]) == "Instance" and not target then target = U.charOf(a[i]) end end
			E.lastMelee = { t = now(), what = nm .. " · " .. U.eqName(), target = target }
			if target then E.lastHit = { t = now(), target = target, tool = U.eqName() } end
		end
		if inst.Parent and inst.Parent:IsA("Tool") or (inst.Parent and inst.Parent.Name == "SPH_Weapon") then
			U.cap(E.gunEv, { t, "⇢ " .. nm, (inst:FindFirstAncestorWhichIsA("Tool") or inst).Name, U.args(a, a.n or #a), tostring(a4 or "") }, 30000)
		elseif grp == "combat" then
			U.cap(E.combat, { t, "⇢", nm, U.args(a, a.n or #a), tostring(a4 or "") }, 60000)
		elseif grp == "mission" then
			U.cap(E.mission, { t, "⇢", nm, U.args(a, a.n or #a), tostring(a4 or "") }, 60000)
		elseif (E.outCount[nm] or 0) <= 200 then
			U.cap(E.other, { t, "⇢", nm, U.args(a, a.n or #a, 600), tostring(a4 or "") }, 20000)
		end
	end
	function U.hookRemote(re)
		if E.hooked[re] then return end
		if not (re:IsA("RemoteEvent") or re:IsA("UnreliableRemoteEvent")) then return end
		E.hooked[re] = true
		E.conns[#E.conns + 1] = re.OnClientEvent:Connect(function(...) pcall(U.recv, re, table.pack(...)) end)
	end
	function U.hookAll(root)
		for _, d in root:GetDescendants() do
			if d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") then pcall(U.hookRemote, d) end
		end
	end
	-- (the server's tracers: whose - the tool sent with it, else the character nearest where it started)
	function U.tracer(a)
		local from, to, tool = a[1], a[2], a[3]
		if typeof(from) ~= "Vector3" then return end
		local owner = (typeof(tool) == "Instance" and U.charOf(tool.Parent or tool)) or nil
		if not owner then
			local best, bd
			for m in E.npcs do
				local r = U.root(m)
				if r and m.Parent then
					local d = (r.Position - from).Magnitude
					if d < 9 and (not bd or d < bd) then best, bd = m, d end
				end
			end
			local me = LP.Character
			local r = U.root(me)
			if r and (r.Position - from).Magnitude < 9 and (not bd or (r.Position - from).Magnitude < bd) then best = me end
			owner = best
		end
		local who = owner and U.who(owner) or "?"
		local gun = (typeof(tool) == "Instance" and tool.Name) or (owner and owner:FindFirstChildWhichIsA("Tool") and owner:FindFirstChildWhichIsA("Tool").Name) or "?"
		U.shot(gun .. " · " .. who .. " (tracer)", from, typeof(to) == "Vector3" and to or nil)
		-- (an enemy's shot: its kind's own record)
		local N = owner and E.npcs[owner]
		if N and N.kind ~= "player" then
			local K = E.kinds[N.kind]
			if K then
				if K.lastShot then
					local g = now() - K.lastShot
					if g < 5 then K.shotGaps[#K.shotGaps + 1] = rd(g, 3) end
				end
				K.lastShot = now()
				K.shots = (K.shots or 0) + 1
				if typeof(to) == "Vector3" then K.shotDist[#K.shotDist + 1] = rd((to - from).Magnitude, 1) end
				K.guns[gun] = (K.guns[gun] or 0) + 1
			end
		end
		if (E.tracerN or 0) < 30000 then
			E.tracerN = (E.tracerN or 0) + 1
			U.cap(E.tracers, { U.T(), who, gun, U.v3(from), U.v3(to), U.args(a, a.n, 300) }, 30000)
		end
	end

	-------------------------------------------------------------------------------------------------- guns, melee, grenades
	function U.statsOf(tool)
		local s = tool:FindFirstChild("SPH_Weapon")
		local mod = s and (s:FindFirstChild("WeaponStats") or s:FindFirstChild("grenadeStats")) or tool:FindFirstChild("grenadeStats", true) or tool:FindFirstChild("WeaponStats", true)
		if not (mod and mod:IsA("ModuleScript")) then return nil, "no WeaponStats / grenadeStats module" end
		local ok, v = pcall(require, mod)
		if not ok then return nil, "require failed: " .. tostring(v) end
		return U.full(v, 0), mod.Name
	end
	function U.gun(tool)
		if not tool:IsA("Tool") then return end
		local G = E.guns[tool.Name]
		if not G then
			local vals = {}
			for _, d in tool:GetDescendants() do
				if d:IsA("ValueBase") then vals[#vals + 1] = sp(d, 3) .. " = " .. U.one(d.Value) end
				if #vals > 120 then break end
			end
			local kids = {}
			for _, c in tool:GetChildren() do kids[#kids + 1] = c.Name .. " [" .. c.ClassName .. "]" end
			local inner = {}
			local sph = tool:FindFirstChild("SPH_Weapon")
			if sph then for _, c in sph:GetDescendants() do inner[#inner + 1] = sp(c, 3) .. " [" .. c.ClassName .. "]" if #inner > 80 then break end end end
			G = { name = tool.Name, attrs = U.full(tool:GetAttributes(), 0), values = vals, kids = table.concat(kids, ", "), sph = table.concat(inner, ", "),
				attrLog = {}, vm = nil, vmSamples = {} }
			E.guns[tool.Name] = G
			E.gunOrder[#E.gunOrder + 1] = tool.Name
			-- (its stats: the module the whole kit reads)
			task.delay(0.3, function()
				if not E.on then return end
				local st, from = U.statsOf(tool)
				G.stats, G.statsFrom = st, from
				-- (and the game's own tables for it: armour pierce, class, weight, rarity)
				local ac = U.mods.armor
				if ac then
					G.ap = (ac.WEAPON_AP and ac.WEAPON_AP[tool.Name]) or (ac.MELEE_AP and ac.MELEE_AP[tool.Name]) or nil
				end
			end)
		end
		if E.toolSeen[tool] then return end
		E.toolSeen[tool] = true
		E.conns[#E.conns + 1] = tool.AttributeChanged:Connect(function(k)
			if E.on then U.cap(G.attrLog, { U.T(), "attr " .. k, U.one(tool:GetAttribute(k)) }, 4000) end
		end)
		local function watchV(d)
			if d:IsA("ValueBase") then
				E.conns[#E.conns + 1] = d.Changed:Connect(function()
					if E.on then U.cap(G.attrLog, { U.T(), sp(d, 3), U.one(d.Value) }, 4000) end
				end)
			end
		end
		for _, d in tool:GetDescendants() do watchV(d) end
		E.conns[#E.conns + 1] = tool.DescendantAdded:Connect(watchV)
		E.conns[#E.conns + 1] = tool.Equipped:Connect(function()
			if E.on then
				E.equipped = tool
				U.cap(E.gunEv, { U.T(), "equipped", tool.Name }, 30000)
			end
		end)
		E.conns[#E.conns + 1] = tool.Unequipped:Connect(function()
			if E.on then
				if E.equipped == tool then E.equipped = nil end
				U.cap(E.gunEv, { U.T(), "unequipped", tool.Name }, 30000)
			end
		end)
		E.conns[#E.conns + 1] = tool.Activated:Connect(function()
			if E.on then U.cap(E.gunEv, { U.T(), "activated", tool.Name }, 30000) end
		end)
		if tool.Parent == LP.Character then E.equipped = tool end
	end
	function U.watchHolder(h)
		if not h then return end
		for _, t in h:GetChildren() do if t:IsA("Tool") then pcall(U.gun, t) end end
		E.conns[#E.conns + 1] = h.ChildAdded:Connect(function(t) if t:IsA("Tool") then task.defer(function() pcall(U.gun, t) end) end end)
	end
	-- (your viewmodel: SPH's arms + gun in the camera)
	function U.viewmodel()
		local cam = workspace.CurrentCamera
		if not cam then return nil end
		local best
		for _, c in cam:GetChildren() do
			if c:IsA("Model") and c:FindFirstChildWhichIsA("BasePart", true) then
				if string.find(string.lower(c.Name), "rig") or string.find(string.lower(c.Name), "view") or string.find(string.lower(c.Name), "arm") then return c end
				best = best or c
			end
		end
		return best
	end
	function U.vmStep()
		local tool = U.eq()
		if not tool then return end
		local G = E.guns[tool.Name]
		local cam = workspace.CurrentCamera
		local vm = U.viewmodel()
		if not (G and cam and vm) then return end
		if not G.vm then
			local ok, tree = pcall(X.snap, vm, { n = C.TreeNodes - 2500 })
			G.vm = ok and tree or nil
			G.vmName = vm.Name
		end
		local okP, piv = pcall(function() return vm:GetPivot() end)
		if not okP then return end
		local rel = cam.CFrame:ToObjectSpace(piv)
		local since = E.myShotAt and rd(now() - E.myShotAt, 3) or nil
		U.cap(G.vmSamples, { U.T(), U.cfs(rel), fn(cam.FieldOfView, 2), (since and since < 0.6) and since or nil }, 6000)
	end
	-- (your own hits, as the kit tells your HUD: true = the head)
	function U.hitmarker(head)
		if not E.on then return end
		U.cap(E.myHits, { U.T(), U.eqName(), "hitmarker", head and "HEAD" or "body" }, 20000)
	end

	-------------------------------------------------------------------------------------------------- enemies (and everyone)
	U.mods = {}
	function U.loadMods()
		local m = REP:FindFirstChild("Modules")
		local cb = m and m:FindFirstChild("Combat")
		local ac = cb and cb:FindFirstChild("EnemyArmorConfig")
		if ac then
			local ok, v = pcall(require, ac)
			if ok and type(v) == "table" then U.mods.armor = v end
		end
	end
	-- (what kind of enemy: the attributes the game itself goes by)
	-- (what kind of enemy: the attributes the game itself goes by. 3.45: Trench's enemies start as "DeadBody" props and are
	--  turned into ShamblerStill / PursuerStill... later - so the kind is read again whenever the name or attributes change;
	--  TD1_Bal = "MEDIUM|ShamblerPacing|..." names the exact variant)
	function U.kindOf(m)
		local ai = m:FindFirstChild("AI")
		local function at(k) local v = m:GetAttribute(k) if v == nil and ai then v = ai:GetAttribute(k) end return v end
		local arch = at("MutatedArchetype")
		local bal = at("TD1_Bal")
		local variant = type(bal) == "string" and string.match(bal, "^[^|]*|([^|]+)") or nil
		if type(arch) == "string" and arch ~= "" then return arch .. (variant and (" · " .. variant) or ""), "MutatedArchetype" end
		for _, k in { "EnemyType", "NOClass", "Role", "HeavyKind", "TrainHazardVehicle", "UB_Exo" } do
			local v = at(k)
			if type(v) == "string" and v ~= "" then return v .. (k ~= "EnemyType" and (" (" .. k .. ")") or ""), k end
		end
		if variant then return variant, "TD1_Bal" end
		local n = string.gsub(tostring(m.Name), "%s*%d+$", "")
		return n, "name"
	end
	function U.armorOf(m)
		local ac = U.mods.armor
		if not ac then return nil end
		local o = {}
		if type(ac.categoryOf) == "function" then local ok, c = pcall(ac.categoryOf, m) if ok then o[#o + 1] = "category = " .. U.one(c) end end
		if type(ac.resolve) == "function" then local ok, av, cat = pcall(ac.resolve, m) if ok then o[#o + 1] = "resolve = " .. U.one(av) .. " / " .. U.one(cat) end end
		if type(ac.avOf) == "function" then
			local ok, av = pcall(ac.avOf, m)
			if ok then
				o[#o + 1] = "armour = " .. U.one(av)
				if type(ac.levelName) == "function" then local ok2, ln = pcall(ac.levelName, av) if ok2 then o[#o + 1] = "level = " .. U.one(ln) end end
			end
		end
		if type(ac.deflectMult) == "function" then local ok, d = pcall(ac.deflectMult, m) if ok then o[#o + 1] = "deflect = " .. U.one(d) end end
		return table.concat(o, ", ")
	end
	function U.isChar(m)
		if not U.isEnemy(m) then return false end
		-- (a uniform / gear model inside an enemy is not an enemy of its own)
		local up = m.Parent and m.Parent:FindFirstAncestorWhichIsA("Model") or nil
		while up do
			if E.npcs[up] then return false end
			up = up.Parent and up.Parent:FindFirstAncestorWhichIsA("Model") or nil
		end
		return true
	end
	-- (the armour lookup in its own thread, given 1s: the game's function may wait on parts that never come)
	function U.armorLater(K, m)
		K.armor = K.armor or "(reading…)"
		task.spawn(function()
			local ok, a = pcall(U.armorOf, m)
			if ok and a then K.armor = a end
		end)
	end
	-- (a kind's record, made the first time a model of it is seen - or seen again after it turned into it)
	function U.newKind(m, kind)
		local K = E.kinds[kind]
		if K then return K end
		local H = U.hum(m)
		local vals = {}
		for _, c in m:GetDescendants() do
			if c:IsA("ValueBase") and #vals < 60 then vals[#vals + 1] = sp(c, 3) .. " = " .. U.one(c.Value) end
		end
		local scripts = {}
		for _, c in m:GetDescendants() do if c:IsA("LuaSourceContainer") and #scripts < 30 then scripts[#scripts + 1] = sp(c, 3) .. " [" .. c.ClassName .. "]" end end
		local ai = m:FindFirstChild("AI")
		K = { kind = kind, n = 0, maxHp = (m:GetAttribute("TD2_MaxHP") or m:GetAttribute("TD2_HP") or (H and H.MaxHealth) or 0),
			hasHumanoid = H ~= nil, walk = H and H.WalkSpeed or 0, name = m.Name, where = sp(m.Parent, 4), vals = table.concat(vals, ", "),
			scripts = table.concat(scripts, ", "), attrs = U.full(m:GetAttributes(), 0), aiAttrs = ai and U.full(ai:GetAttributes(), 0) or nil,
			tags = (function() local ok, t = pcall(function() return m:GetTags() end) return ok and table.concat(t, ", ") or "" end)(),
			armor = nil, anims = {}, animOrder = {}, speeds = {}, deaths = {}, lives = {}, model = nil,
			shotGaps = {}, shotDist = {}, guns = {}, weapons = {}, from = {} }
		E.kinds[kind] = K
		E.kindOrder[#E.kindOrder + 1] = kind
		U.armorLater(K, m)
		local cfg = m:FindFirstChild("npcConfig", true)
		if cfg and cfg:IsA("ModuleScript") then
			local ok, v = pcall(require, cfg)
			K.config = ok and U.full(v, 0) or ("-- require failed: " .. tostring(v))
		end
		for _, c in m:GetDescendants() do
			if (c:IsA("Tool") or c.Name == "WeaponRig" or c.Name == "Weapon") and #K.weapons < 12 then
				local inner = c:IsA("Tool") and c.Name or (c:FindFirstChildWhichIsA("Model") and c:FindFirstChildWhichIsA("Model").Name or c.Name)
				K.weapons[#K.weapons + 1] = inner
				if c:IsA("Tool") then
					local st = U.statsOf(c)
					if st then K.weaponStats = K.weaponStats or {} K.weaponStats[c.Name] = st end
				end
			end
		end
		task.delay(1, function()
			if E.on and m.Parent and not K.model then
				local ok, tree = pcall(X.snap, m, { n = C.TreeNodes - 2500 })
				K.model = ok and tree or nil
			end
		end)
		return K
	end
	-- (the kind again: a corpse that got up, a model renamed, an archetype set late)
	function U.reclass(N)
		local m = N.m
		if N.kind == "player" or not m.Parent then return end
		local kind = U.kindOf(m)
		if kind == N.kind then return end
		local old = N.kind
		U.cap(E.npcEv, { U.T(), N.who, "became " .. kind, "was " .. tostring(old), m.Name }, 40000)
		N.kind = kind
		N.who = U.who(m)
		local K = U.newKind(m, kind)
		K.n = K.n + 1
		K.from[old] = (K.from[old] or 0) + 1
		-- (a fresh look at it now it is what it is)
		K.attrs = U.full(m:GetAttributes(), 0)
		local ai = m:FindFirstChild("AI")
		if ai then K.aiAttrs = U.full(ai:GetAttributes(), 0) end
		U.armorLater(K, m)
		K.name = m.Name
		local mx = m:GetAttribute("TD2_MaxHP") or m:GetAttribute("TD2_HP")
		if type(mx) == "number" then K.maxHp = mx end
	end
	function U.npc(m)
		if E.npcs[m] or not U.isChar(m) then return end
		-- (your own first-person arms / gun in the camera are not enemies)
		local cam = workspace.CurrentCamera
		if cam and m:IsDescendantOf(cam) then return end
		local isP = P:GetPlayerFromCharacter(m) ~= nil
		local H = U.hum(m)
		local kind = isP and "player" or U.kindOf(m)
		local N = { noHum = H == nil, m = m, who = U.who(m), kind = kind, born = now(), conns = {}, last = nil, hits = {}, animators = {} }
		E.npcs[m] = N
		E.npcOrder[#E.npcOrder + 1] = N
		local function KK() return N.kind ~= "player" and E.kinds[N.kind] or nil end
		if not isP then U.newKind(m, kind).n = E.kinds[kind].n + 1 end
		local function c(sig, f) N.conns[#N.conns + 1] = sig:Connect(f) end
		local dead = false
		-- (damage: the Humanoid's health or Trench's own TD2_HP attribute, whichever moves)
		local function damaged(d, hp, how)
			if not E.on or d <= 0 then return end
			local t = U.T()
			if m == LP.Character then pcall(U.hurtMe, d, hp) return end
			local by
			if E.lastHit and E.lastHit.target == m and now() - E.lastHit.t < 0.5 then by = "your " .. E.lastHit.tool
			elseif E.lastMyShot and now() - E.lastMyShot.t < 0.35 then by = "your " .. E.lastMyShot.tool .. "?" end
			if E.lastMelee and now() - E.lastMelee.t < 0.4 and (E.lastMelee.target == nil or E.lastMelee.target == m) then
				by = (by and (by .. " / ") or "") .. "melee " .. tostring(E.lastMelee.what)
			end
			U.cap(N.hits, { t, rd(d, 2), rd(hp, 1), by, how }, 300)
			if by and (string.find(by, "your ") or string.find(by, "melee ")) then
				U.cap(E.myDamage, { t, U.eqName(), N.who, rd(d, 2), rd(hp, 1), rd(U.dist(m, LP.Character), 1), how }, 20000)
			end
			if hp <= 0 and not dead then
				dead = true
				local life = rd(now() - N.born, 2)
				U.cap(E.deaths, { t, N.who, N.kind, life, by or "?", rd(U.dist(m, LP.Character), 1) }, 20000)
				local K = KK()
				if K then K.deaths[#K.deaths + 1] = by or "?" K.lives[#K.lives + 1] = life end
			end
		end
		if H then
			local lastHp = H.Health
			c(H.HealthChanged, function(hp)
				local d = lastHp - hp
				lastHp = hp
				damaged(d, hp, "Humanoid")
			end)
		end
		local lastAttr = m:GetAttribute("TD2_HP")
		c(m:GetAttributeChangedSignal("TD2_HP"), function()
			local v = m:GetAttribute("TD2_HP")
			if type(v) == "number" and type(lastAttr) == "number" then damaged(lastAttr - v, v, "TD2_HP") end
			lastAttr = v
		end)
		if H then c(H:GetPropertyChangedSignal("WalkSpeed"), function()
			if E.on and not isP then U.cap(E.npcEv, { U.T(), N.who, "WalkSpeed", fn(H.WalkSpeed, 2) }, 40000) end
		end) end
		if H then c(H.StateChanged, function(_, st)
			if E.on and (m == LP.Character or not isP) then
				local nm = st.Name
				if nm == "Physics" or nm == "Ragdoll" or nm == "FallingDown" or nm == "Dead" or nm == "PlatformStanding" or nm == "GettingUp" then
					U.cap(m == LP.Character and E.me or E.npcEv, { U.T(), N.who, "state " .. nm }, 40000)
				end
			end
		end) end
		local function watchV(v)
			if v:IsA("ValueBase") and not (H and v:IsDescendantOf(H)) then
				c(v.Changed, function()
					if E.on then U.cap(m == LP.Character and E.me or E.npcEv, { U.T(), N.who, sp(v, 3), U.one(v.Value) }, 40000) end
				end)
			end
		end
		for _, v in m:GetDescendants() do watchV(v) end
		c(m.AttributeChanged, function(k)
			if not E.on then return end
			if k ~= "TD2_HP" then U.cap(m == LP.Character and E.me or E.npcEv, { U.T(), N.who, "attr " .. k, U.one(m:GetAttribute(k)) }, 40000) end
			if not isP then task.defer(function() pcall(U.reclass, N) end) end
		end)
		if not isP then
			c(m:GetPropertyChangedSignal("Name"), function()
				if E.on then task.defer(function() pcall(U.reclass, N) end) end
			end)
		end
		local function watchAI(ai)
			c(ai.AttributeChanged, function(k)
				if not E.on then return end
				U.cap(E.npcEv, { U.T(), N.who, "AI attr " .. k, U.one(ai:GetAttribute(k)) }, 40000)
				task.defer(function() pcall(U.reclass, N) end)
			end)
		end
		if m:FindFirstChild("AI") then watchAI(m.AI) end
		-- (animations: every Animator / AnimationController in the model, now and later - the game may add its own)
		local function onTrack(tr)
			if not E.on then return end
			local id = aid(tr.Animation and tr.Animation.AnimationId) or "?"
			local nm = tr.Animation and tr.Animation.Name or tr.Name
			if nm == "Animation" and tr.Name ~= "Animation" and tr.Name ~= "AnimationTrack" then nm = tr.Name end
			local pr = tr.Priority and tr.Priority.Name or "?"
			N.last = { t0 = now(), name = nm, id = id, prio = pr }
			local K = KK()
			if K then
				local key = nm .. " (" .. id .. ")"
				local A = K.anims[key]
				if not A then
					A = { key = key, n = 0, len = tr.Length, prio = pr, looped = tr.Looped }
					K.anims[key] = A
					K.animOrder[#K.animOrder + 1] = key
				end
				A.n = A.n + 1
				if (A.len or 0) <= 0 then
					task.delay(0.5, function() pcall(function() if (A.len or 0) <= 0 then A.len = tr.Length end end) end)
				end
			end
			if m == LP.Character then
				U.cap(E.myAnims, { U.T(), nm, id, pr, fn(tr.Length, 3) }, 20000)
			elseif not isP then
				U.cap(E.npcEv, { U.T(), N.who, "▶ " .. nm, id, pr, fn(tr.Length, 3), rd(U.dist(m, LP.Character), 1) }, 40000)
			end
		end
		local function hookAnim(a)
			if N.animators[a] then return end
			if a:IsA("Animator") then
				N.animators[a] = true
				c(a.AnimationPlayed, onTrack)
			end
		end
		for _, d in m:GetDescendants() do hookAnim(d) end
		local anyAnimator = next(N.animators) ~= nil
		if not anyAnimator and H then c(H.AnimationPlayed, onTrack) end
		if H then
			c(H.AncestryChanged, function()
				if E.on and not H:IsDescendantOf(m) and m.Parent then
					N.noHum = true
					U.cap(E.npcEv, { U.T(), N.who, "Humanoid removed (the game's own body from here: health = TD2_HP)" }, 40000)
				end
			end)
		end
		c(m.DescendantAdded, function(d)
			if not E.on then return end
			if d:IsA("Animator") then hookAnim(d)
			elseif d:IsA("ValueBase") then watchV(d)
			elseif d.Name == "AI" and d.Parent == m then watchAI(d) end
		end)
		-- (and what it already had playing when it was found)
		for a in N.animators do
			pcall(function() for _, tr in a:GetPlayingAnimationTracks() do onTrack(tr) end end)
		end
		c(m.AncestryChanged, function()
			if not m:IsDescendantOf(workspace) then
				for _, x in N.conns do pcall(function() x:Disconnect() end) end
				N.gone = U.T()
				E.npcs[m] = nil
			end
		end)
	end
	function U.dist(a, b)
		local ra, rb = U.root(a), U.root(b)
		if not (ra and rb) then return math.huge end
		return (ra.Position - rb.Position).Magnitude
	end
	-- (you were hurt: by whom, the attack's wind-up)
	function U.hurtMe(d, hp)
		local me = LP.Character
		local best, bd
		for m, N in E.npcs do
			if m ~= me and N.kind ~= "player" and N.kind ~= "DeadBody" and m.Parent then
				local dd = U.dist(m, me)
				if dd < 16 and (not bd or dd < bd) then best, bd = N, dd end
			end
		end
		local row = { U.T(), "hurt", rd(d, 2), rd(hp, 1) }
		if best then
			row[#row + 1] = best.who
			row[#row + 1] = best.kind
			row[#row + 1] = rd(bd, 2)
			if best.last and now() - best.last.t0 < 3 then
				row[#row + 1] = best.last.name
				row[#row + 1] = rd(now() - best.last.t0, 3)
				local K = E.kinds[best.kind]
				if K then
					K.hitsOnYou = K.hitsOnYou or {}
					U.cap(K.hitsOnYou, { best.last.name, rd(now() - best.last.t0, 3), rd(d, 2), rd(bd, 2) }, 400)
				end
			end
		else
			row[#row + 1] = "nothing near (shot / explosion / fall?)"
		end
		if E.lastIn and now() - E.lastIn.t < 0.3 then row[#row + 1] = "with " .. E.lastIn.name end
		U.cap(E.combat, row, 60000)
	end
	function U.speedStep()
		for m, N in E.npcs do
			if N.kind ~= "player" and m.Parent then
				local r = U.root(m)
				local K = E.kinds[N.kind]
				if r and K and #K.speeds < 600 then
					local v = (r.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
					if v > 0.5 then K.speeds[#K.speeds + 1] = rd(v, 1) end
				end
			end
		end
	end
	-- (anyone with a Humanoid anywhere in the workspace)
	function U.scan()
		for _, d in workspace:GetDescendants() do
			if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") then pcall(U.npc, d.Parent)
			elseif d:IsA("Model") and U.isEnemy(d) then pcall(U.npc, d) end
		end
	end
	-- (the game's enemy folders: their children, every 2s - catches bodies whose attributes came after they appeared)
	function U.isEnemyFolder(f)
		local n = string.lower(f.Name)
		return string.find(n, "enem", 1, true) or string.find(n, "npc", 1, true) or string.find(n, "crawler", 1, true)
			or string.find(n, "boss", 1, true) or string.find(n, "heav", 1, true) or string.find(n, "mob", 1, true)
	end
	function U.folderSweep()
		local seen = 0
		for f in E.efolders do
			if f.Parent then
				for _, m in f:GetChildren() do
					if m:IsA("Model") and not E.npcs[m] then pcall(U.npc, m) end
					seen = seen + 1
				end
			else
				E.efolders[f] = nil
			end
			if seen > 3000 then break end
		end
	end

	-------------------------------------------------------------------------------------------------- you
	function U.me(ch)
		if not ch then return end
		pcall(U.npc, ch)
		U.watchHolder(ch)
		for k, v in ch:GetAttributes() do U.cap(E.me, { U.T(), "char attr (now)", k, U.one(v) }, 40000) end
	end

	-------------------------------------------------------------------------------------------------- the mission
	function U.mission()
		for _, root in { REP, workspace } do
			for k, v in root:GetAttributes() do U.cap(E.mission, { 0, root.Name .. " attr (at start)", k, U.one(v) }, 60000) end
			E.conns[#E.conns + 1] = root.AttributeChanged:Connect(function(k)
				if E.on then U.cap(E.mission, { U.T(), root.Name .. " attr", k, U.one(root:GetAttribute(k)) }, 60000) end
			end)
		end
		-- (values kept at the top of ReplicatedStorage / the workspace, and objective folders)
		for _, root in { REP, workspace } do
			for _, v in root:GetChildren() do
				if v:IsA("ValueBase") then
					U.cap(E.flags0, { root.Name .. "." .. v.Name, U.one(v.Value) }, 2000)
					E.conns[#E.conns + 1] = v.Changed:Connect(function()
						if E.on then U.cap(E.mission, { U.T(), "value", root.Name .. "." .. v.Name, U.one(v.Value) }, 60000) end
					end)
				end
			end
		end
		for _, n in { "CityObjectives", "MajorOrderProgress", "Objectives", "Waypoints", "VisualWaypoints", "Objective", "MissionData", "GameData", "RoundInfo" } do
			local F = REP:FindFirstChild(n) or workspace:FindFirstChild(n)
			if F then
				for _, c in F:GetChildren() do U.cap(E.mission, { 0, n .. " (at start)", c.Name, c.ClassName, c:IsA("ValueBase") and U.one(c.Value) or U.full(c:GetAttributes(), 0) }, 60000) end
				E.conns[#E.conns + 1] = F.ChildAdded:Connect(function(c) if E.on then U.cap(E.mission, { U.T(), n .. " +", c.Name, c.ClassName }, 60000) end end)
				E.conns[#E.conns + 1] = F.ChildRemoved:Connect(function(c) if E.on then U.cap(E.mission, { U.T(), n .. " -", c.Name }, 60000) end end)
				E.conns[#E.conns + 1] = F.DescendantAdded:Connect(function(c)
					if E.on and c:IsA("ValueBase") then
						E.conns[#E.conns + 1] = c.Changed:Connect(function() if E.on then U.cap(E.mission, { U.T(), n .. " value", sp(c, 3), U.one(c.Value) }, 60000) end end)
					end
				end)
				for _, c in F:GetDescendants() do
					if c:IsA("ValueBase") then
						E.conns[#E.conns + 1] = c.Changed:Connect(function() if E.on then U.cap(E.mission, { U.T(), n .. " value", sp(c, 3), U.one(c.Value) }, 60000) end end)
					end
				end
			end
		end
		-- (the map: what's at the top of the workspace, and what comes and goes there)
		for _, c in workspace:GetChildren() do
			if not (c:IsA("Terrain") or c:IsA("Camera")) then
				local n = 0
				pcall(function() n = #c:GetDescendants() end)
				U.cap(E.map0, { c.Name, c.ClassName, n }, 3000)
			end
		end
		E.conns[#E.conns + 1] = workspace.ChildAdded:Connect(function(c)
			if E.on and not P:GetPlayerFromCharacter(c) then U.cap(E.mission, { U.T(), "workspace +", c.Name, c.ClassName }, 60000) end
		end)
		E.conns[#E.conns + 1] = workspace.ChildRemoved:Connect(function(c)
			if E.on and not P:GetPlayerFromCharacter(c) then U.cap(E.mission, { U.T(), "workspace -", c.Name }, 60000) end
		end)
		-- (sounds at the top of the workspace / SoundService: themes, alarms, voice lines)
		for _, root in { workspace, game:GetService("SoundService") } do
			for _, s in root:GetDescendants() do
				if s:IsA("Sound") and (s.Parent == root or s.Parent:IsA("SoundGroup") or s.Parent:IsA("Folder")) then
					E.conns[#E.conns + 1] = s.Played:Connect(function()
						if E.on then U.cap(E.mission, { U.T(), "sound", sp(s, 3), aid(s.SoundId) or "?", fn(s.Volume, 2), s.Looped and "looped" or "" }, 60000) end
					end)
				end
			end
		end
		-- (your player: class, subclass, level...)
		for k, v in LP:GetAttributes() do U.cap(E.player0, { k, U.one(v) }, 2000) end
		E.conns[#E.conns + 1] = LP.AttributeChanged:Connect(function(k)
			if E.on then U.cap(E.mission, { U.T(), "player attr", k, U.one(LP:GetAttribute(k)) }, 60000) end
		end)
		local ls = LP:FindFirstChild("leaderstats")
		if ls then
			for _, v in ls:GetChildren() do
				if v:IsA("ValueBase") then
					U.cap(E.player0, { "leaderstats." .. v.Name, U.one(v.Value) }, 2000)
					E.conns[#E.conns + 1] = v.Changed:Connect(function() if E.on then U.cap(E.mission, { U.T(), "leaderstats", v.Name, U.one(v.Value) }, 60000) end end)
				end
			end
		end
	end
	-- (what you carry)
	function U.loadout()
		local o = {}
		for _, h in { LP:FindFirstChildOfClass("Backpack"), LP.Character } do
			if h then for _, t in h:GetChildren() do if t:IsA("Tool") then o[#o + 1] = t.Name end end end
		end
		return table.concat(o, ", ")
	end

	-------------------------------------------------------------------------------------------------- start / stop
	function E.start()
		if E.on then return end
		E.on, E.t0, E.when = true, now(), os.date("%Y-%m-%d %H:%M:%S")
		E.conns, E.hooked, E.toolSeen = {}, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
		E.ids, E.bIn, E.bOut = {}, {}, {}
		E.inCount, E.outCount = {}, {}
		E.combat, E.mission, E.gunEv, E.tracers, E.myShots, E.myHits, E.myDamage, E.myKills, E.other = {}, {}, {}, {}, {}, {}, {}, {}, {}
		E.shots, E.shotOrder, E.guns, E.gunOrder, E.tracerN = {}, {}, {}, {}, 0
		E.npcs, E.npcOrder, E.kinds, E.kindOrder, E.npcEv, E.deaths = setmetatable({}, { __mode = "k" }), {}, {}, {}, {}, {}
		E.me, E.myAnims, E.flags0, E.map0, E.player0, E.path, E.loadouts = {}, {}, {}, {}, {}, {}, {}
		E.equipped, E.lastMyShot, E.lastMelee, E.lastIn, E.myShotAt, E.lastHit = nil, nil, nil, nil, nil, nil
		pcall(U.loadMods)
		pcall(U.serde)
		-- remotes: every one in ReplicatedStorage (SPH's bridge read packet by packet)
		pcall(U.hookAll, REP)
		E.conns[#E.conns + 1] = REP.DescendantAdded:Connect(function(d)
			if E.on and (d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent")) then task.defer(function() pcall(U.hookRemote, d) end) end
		end)
		-- (your hits: the kit's HitmarkerLocal)
		local hm = REP:FindFirstChild("HitmarkerLocal")
		if hm and hm:IsA("BindableEvent") then E.conns[#E.conns + 1] = hm.Event:Connect(function(h) pcall(U.hitmarker, h) end) end
		-- (melee: the server's swing / hit both ways; for "what hit it")
		for _, d in REP:GetDescendants() do
			if (d.Name == "MeleeHit" or d.Name == "MeleeSwing") and d:IsA("RemoteEvent") then
				E.conns[#E.conns + 1] = d.OnClientEvent:Connect(function(...)
					local a = table.pack(...)
					local what, target
					for i = 1, a.n do
						if typeof(a[i]) == "Instance" then
							if a[i]:IsA("Tool") then what = a[i].Name
							elseif not target then target = U.charOf(a[i]) end
						end
					end
					E.lastMelee = { t = now(), what = what or (d.Name .. " · " .. U.eqName()), target = target }
				end)
			end
		end
		-- everyone with a Humanoid
		task.spawn(function() pcall(U.scan) end)
		E.efolders = setmetatable({}, { __mode = "k" })
		for _, d in workspace:GetDescendants() do
			if (d:IsA("Folder") or d:IsA("Model")) and U.isEnemyFolder(d) and not U.isEnemy(d) then E.efolders[d] = true end
		end
		E.conns[#E.conns + 1] = workspace.DescendantAdded:Connect(function(d)
			if not E.on then return end
			if d:IsA("Humanoid") then
				task.delay(0.3, function() if E.on and d.Parent and d.Parent:IsA("Model") then pcall(U.npc, d.Parent) end end)
			elseif d:IsA("Model") then
				task.delay(0.5, function() if E.on and d.Parent and not E.npcs[d] and U.isEnemy(d) then pcall(U.npc, d) end end)
			elseif d:IsA("Folder") and U.isEnemyFolder(d) then
				E.efolders[d] = true
			end
		end)
		-- (and by the game's own tags)
		for _, tg in E.ENEMY_TAGS do
			local CS = game:GetService("CollectionService")
			for _, m in CS:GetTagged(tg) do if typeof(m) == "Instance" and m:IsA("Model") and m:IsDescendantOf(workspace) then pcall(U.npc, m) end end
			E.conns[#E.conns + 1] = CS:GetInstanceAddedSignal(tg):Connect(function(m)
				if E.on and typeof(m) == "Instance" and m:IsA("Model") then task.delay(0.2, function() if m:IsDescendantOf(workspace) then pcall(U.npc, m) end end) end
			end)
		end
		-- you, your gear
		task.spawn(function() pcall(U.me, LP.Character) end)
		E.conns[#E.conns + 1] = LP.CharacterAdded:Connect(function(ch)
			task.delay(0.5, function()
				if E.on then
					pcall(U.me, ch)
					U.cap(E.loadouts, { U.T(), "respawned", U.loadout() }, 400)
				end
			end)
		end)
		task.spawn(function() U.watchHolder(LP:FindFirstChildOfClass("Backpack") or LP:WaitForChild("Backpack", 10)) end)
		task.delay(2, function() if E.on then U.cap(E.loadouts, { U.T(), "at start", U.loadout() }, 400) end end)
		pcall(U.mission)
		-- (20/s: the viewmodel; 2/s: speeds; 1/s: where you are)
		local acc, acc2, acc3 = 0, 0, 0
		E.conns[#E.conns + 1] = RS.RenderStepped:Connect(function(dt)
			if not E.on then return end
			acc, acc2, acc3 = acc + dt, acc2 + dt, acc3 + dt
			if acc >= 0.05 then acc = 0 pcall(U.vmStep) end
			if acc2 >= 0.5 then
				acc2 = 0
				pcall(U.speedStep)
				E.sweepN = (E.sweepN or 0) + 1
				if E.sweepN % 4 == 0 then task.spawn(function() pcall(U.folderSweep) end) end
			end
			if acc3 >= 1 then
				acc3 = 0
				local r = U.root(LP.Character)
				local H = U.hum(LP.Character)
				if r then U.cap(E.path, { U.T(), U.v3(r.Position), H and rd(H.Health, 1) or nil, U.eqName() }, 20000) end
			end
		end)
	end
	function E.stop()
		if not E.on then return end
		E.on = false
		for _, c in E.conns do pcall(function() c:Disconnect() end) end
		for _, N in E.npcOrder do for _, c in N.conns do pcall(function() c:Disconnect() end) end end
		E.conns = {}
	end

	-------------------------------------------------------------------------------------------------- write-ups
	local function head(a, what)
		a("-- MoveLogger 3.47 · Trench session (advanced) · " .. what .. " · " .. tostring(E.when) .. " · " .. fn(now() - (E.t0 or now()), 0) .. "s · place " .. tostring(game.PlaceId))
		a("-- (first numbers = seconds from the session start)")
	end
	local function row(e)
		local x = {}
		for i = 1, #e do
			local v = e[i]
			x[i] = type(v) == "string" and qs(v) or (type(v) == "number" and fn(v, 3)) or qs(tostring(v))
		end
		return "{ " .. table.concat(x, ", ") .. " }"
	end
	local function stat(list)
		if not list or #list == 0 then return "nil" end
		local mn, mx, sum = math.huge, -math.huge, 0
		for _, x in list do mn = math.min(mn, x) mx = math.max(mx, x) sum = sum + x end
		return string.format("{ Min = %s, Avg = %s, Max = %s, N = %d }", fn(mn, 3), fn(sum / #list, 3), fn(mx, 3), #list)
	end
	local function cnt(t)
		local o = {}
		for k, n in pairs(t or {}) do o[#o + 1] = { k, n } end
		table.sort(o, function(x, y) return x[2] > y[2] end)
		local s = {}
		for i, p in o do if i > 300 then break end s[#s + 1] = "[" .. qs(p[1]) .. "] = " .. p[2] end
		return "{ " .. table.concat(s, ", ") .. " }"
	end
	-- (3.47) one section on its own: if it fails, what it wrote is taken back and a comment says why
	local function section(L, label, f)
		local n0 = #L
		local ok, err = pcall(f)
		if not ok then
			for i = #L, n0 + 1, -1 do L[i] = nil end
			L[#L + 1] = "\t\t-- " .. tostring(label) .. " failed: " .. string.gsub(tostring(err), "\n", " ")
		end
	end
	local function tree(node, ind)
		if not node then return "nil" end
		local ok, txt = pcall(X.treeLua, node, ind)
		if not ok then return "nil -- the builder failed: " .. qs(tostring(txt)) end
		return "function() return " .. (string.gsub(txt, "^%s+", "")) .. " end"
	end
	local function rows(a, name, list, ind)
		ind = ind or "\t"
		a(ind .. name .. " = {")
		for _, e in list do a(ind .. "\t" .. row(e) .. ",") end
		a(ind .. "},")
	end
	function E.gunsText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "guns, melee, grenades")
		a("-- Guns = each tool you held: Stats (its SPH_Weapon.WeaponStats - or grenadeStats - module, written out: fireRate, fireMode,")
		a("--   muzzleVelocity, projectile, damage, recoil, tracers...), ArmourPierce (the game's EnemyArmorConfig for it), Attributes,")
		a("--   Values (Ammo...), Children, SPH_Weapon (what's in it), Changes (attributes / values: ammo, fire mode, attachments...),")
		a("--   Viewmodel (the model in the camera, a builder, once) and ViewmodelSamples { t, viewmodel from camera {x,y,z | rx,ry,rz°},")
		a("--   FOV, seconds since your last shot (if < 0.6) } 20/s - sway, recoil after each shot, ADS.")
		a("-- Shots = by gun and shooter: N, Gaps (seconds between shots = the real fire rate; 60 / gap = RPM), Distance (tracer")
		a("--   length) - yours from PlayerFire, players' from ReplicateFire, everyone's (enemies too) from the server's tracers.")
		a("-- Tracers = { t, who, gun, from, to, args }. GunTraffic = the kit's packets for your guns both ways (Reload, PlayerChamber,")
		a("--   MoveBolt, SwitchFireMode, MagGrab, attachments, drops...), equips. YourShots = each PlayerFire you sent. YourHits =")
		a("--   each BulletHit you sent { t, gun, target, args } and each hitmarker (HEAD / body). YourDamage = { t, gun, whom, damage,")
		a("--   health left, distance } (its health dropping just after). YourKills = the server's kill confirms.")
		a("return {")
		a("\tGuns = {")
		for _, nm in E.gunOrder do section(L, nm, function()
			local G = E.guns[nm]
			a("\t\t[" .. qs(nm) .. "] = {")
			a("\t\t\tStats = " .. (G.stats or ("nil -- " .. qs(tostring(G.statsFrom or "not read")))) .. ",")
			a("\t\t\tStatsModule = " .. qs(tostring(G.statsFrom)) .. ", ArmourPierce = " .. tostring(G.ap) .. ",")
			a("\t\t\tAttributes = " .. tostring(G.attrs) .. ",")
			a("\t\t\tValues = { " .. table.concat((function() local o = {} for _, v in G.values do o[#o + 1] = qs(v) end return o end)(), ", ") .. " },")
			a("\t\t\tChildren = " .. qs(G.kids) .. ", SPH_Weapon = " .. qs(G.sph) .. ",")
			rows(a, "Changes", G.attrLog, "\t\t\t")
			a("\t\t\tViewmodel = " .. tree(G.vm, "\t\t\t") .. ",")
			rows(a, "ViewmodelSamples", G.vmSamples, "\t\t\t")
			a("\t\t},")
		end) end
		a("\t},")
		a("\tShots = {")
		for _, k in E.shotOrder do
			local W = E.shots[k]
			a("\t\t[" .. qs(k) .. "] = { N = " .. W.n .. ", Gaps = " .. stat(W.gaps) .. ", Distance = " .. stat(W.dist) .. " },")
		end
		a("\t},")
		rows(a, "Tracers", E.tracers)
		rows(a, "GunTraffic", E.gunEv)
		rows(a, "YourShots", E.myShots)
		rows(a, "YourHits", E.myHits)
		rows(a, "YourDamage", E.myDamage)
		rows(a, "YourKills", E.myKills)
		a("}")
		return table.concat(L, "\n")
	end
	function E.enemiesText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "enemies")
		a("-- Kinds = each kind (its EnemyType / NOClass / Role / MutatedArchetype / HeavyKind attribute, else its name without the number):")
		a("--   (3.45: the archetype · the exact variant from TD1_Bal; WasFirst = what it was before it turned into this - e.g. a")
		a("--   DeadBody that got up) how many, the model's name and where it lives, MaxHealth / WalkSpeed at first, Armour (the game's EnemyArmorConfig:")
		a("--   category, armour value / level, deflect), Attributes (and its AI child's), Tags, Config (its npcConfig module, written")
		a("--   out), Weapons (and their WeaponStats), Values, Scripts, Animations (name (id) → plays, length, priority, looped), Speeds")
		a("--   (sampled while moving, 2/s), Lives (seconds from appearing to dying), KilledBy, Shooting (its tracers: N, Gaps = its fire")
		a("--   rate, Distance, by gun), HitsOnYou { its animation, seconds from its start to your health dropping = the real wind-up,")
		a("--   damage, distance }, Model (a builder, once).")
		a("-- Events = every enemy's action animations (▶ name, id, priority, length, distance from you), WalkSpeed / values /")
		a("--   attributes / AI attributes / ragdoll states changing. Deaths = { t, who, kind, lived, killed by, distance }. Hits =")
		a("--   per enemy { t, damage, health left, by }.")
		a("return {")
		a("\tKinds = {")
		for _, k in E.kindOrder do section(L, k, function()
			local K = E.kinds[k]
			a("\t\t[" .. qs(k) .. "] = {")
			a("\t\t\tSeen = " .. tostring(K.n) .. ", HasHumanoid = " .. tostring(K.hasHumanoid) .. ", WasFirst = " .. cnt(K.from) .. ", Name = " .. qs(K.name) .. ", Where = " .. qs(K.where) .. ", MaxHealth = " .. fn(tonumber(K.maxHp) or 0, 1) .. ", WalkSpeed = " .. fn(tonumber(K.walk) or 0, 2) .. ",")
			a("\t\t\tArmour = " .. qs(tostring(K.armor or "")) .. ", Tags = " .. qs(K.tags or "") .. ",")
			a("\t\t\tAttributes = " .. tostring(K.attrs) .. ", AIAttributes = " .. tostring(K.aiAttrs) .. ",")
			a("\t\t\tConfig = " .. tostring(K.config or "nil") .. ",")
			a("\t\t\tWeapons = " .. qs(table.concat(K.weapons, ", ")) .. ",")
			if K.weaponStats then
				a("\t\t\tWeaponStats = {")
				for wn, st in pairs(K.weaponStats) do a("\t\t\t\t[" .. qs(wn) .. "] = " .. st .. ",") end
				a("\t\t\t},")
			end
			a("\t\t\tValues = " .. qs(K.vals) .. ", Scripts = " .. qs(K.scripts) .. ",")
			a("\t\t\tAnimations = {")
			for _, ak in K.animOrder do
				local A = K.anims[ak]
				a("\t\t\t\t[" .. qs(ak) .. "] = { Plays = " .. A.n .. ", Length = " .. fn(A.len or 0, 3) .. ", Priority = " .. qs(A.prio) .. ", Looped = " .. tostring(A.looped) .. " },")
			end
			a("\t\t\t},")
			a("\t\t\tSpeeds = " .. stat(K.speeds) .. ", Lives = " .. stat(K.lives) .. ",")
			local kb = {}
			for _, b in K.deaths do kb[b] = (kb[b] or 0) + 1 end
			a("\t\t\tKilledBy = " .. cnt(kb) .. ",")
			a("\t\t\tShooting = { N = " .. tostring(K.shots or 0) .. ", Gaps = " .. stat(K.shotGaps) .. ", Distance = " .. stat(K.shotDist) .. ", ByGun = " .. cnt(K.guns) .. " },")
			rows(a, "HitsOnYou", K.hitsOnYou or {}, "\t\t\t")
			a("\t\t\tModel = " .. tree(K.model, "\t\t\t") .. ",")
			a("\t\t},")
		end) end
		a("\t},")
		rows(a, "Events", E.npcEv)
		rows(a, "Deaths", E.deaths)
		a("\tHits = {")
		for i, N in E.npcOrder do
			if #N.hits > 0 then section(L, "hits " .. tostring(N.who), function()
				a("\t\t[" .. qs(N.who .. " #" .. tostring(i)) .. "] = {")
				for _, e in N.hits do a("\t\t\t" .. row(e) .. ",") end
				a("\t\t},")
			end) end
		end
		a("\t},")
		a("}")
		return table.concat(L, "\n")
	end
	function E.combatText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "your fight")
		a("-- Combat = in order: combat remotes both ways (⇢ you sent, ⇠ the server: melee swings / hits, dodges, heals, abilities,")
		a("--   class looks, elemental rounds, explosions near you (ExplosionRing), kill confirms...), the kit's combat packets")
		a("--   (grenades: create / throw / spawn / power / explode / smoke / lingering fire; leans; fall damage), and every time you")
		a("--   were hurt { t, \"hurt\", damage, health left, nearest enemy, its kind, distance, its animation, seconds since it")
		a("--   started, the remote with it }.")
		a("-- You = your character's attributes / values (downed, bleeding, fractures, stance...), ragdoll / fall states changing.")
		a("--   YourAnimations = every animation on you { t, name, id, priority, length }. Other = remotes in no group (first 200 each).")
		a("-- Received / Sent = every remote counted; BridgeIn / BridgeOut = every SPH packet counted by name.")
		a("return {")
		rows(a, "Combat", E.combat)
		rows(a, "You", E.me)
		rows(a, "YourAnimations", E.myAnims)
		rows(a, "Other", E.other)
		a("\tReceived = " .. cnt(E.inCount) .. ",")
		a("\tSent = " .. cnt(E.outCount) .. ",")
		a("\tBridgeIn = " .. cnt(E.bIn) .. ",")
		a("\tBridgeOut = " .. cnt(E.bOut) .. ",")
		local ids = {}
		for v, n in pairs(E.ids or {}) do ids[#ids + 1] = qs(n) .. " = " .. qs(v) end
		table.sort(ids)
		a("\tBridgeIds = { " .. table.concat(ids, ", ") .. " },")
		a("}")
		return table.concat(L, "\n")
	end
	function E.missionText()
		local L = {}
		local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
		head(a, "the mission")
		a("-- Player = your player's attributes (class, subclass, level...) and leaderstats at the start. Values = the values at the")
		a("--   top of ReplicatedStorage / the workspace. Map = what was at the top of the workspace { name, class, parts }.")
		a("-- Mission = in order: attributes / values / objectives changing, mission remotes both ways (objectives, waves, captures,")
		a("--   extraction, votes, summary, rewards...), the kit's system messages, the map changing (workspace + / -), sounds playing.")
		a("-- Path = where you were, 1/s { t, position, health, tool }. Loadout = what you carried.")
		a("return {")
		rows(a, "Player", E.player0)
		rows(a, "Values", E.flags0)
		rows(a, "Map", E.map0)
		rows(a, "Mission", E.mission)
		rows(a, "Path", E.path)
		rows(a, "Loadout", E.loadouts)
		a("}")
		return table.concat(L, "\n")
	end
	function E.save(tag, note)
		if not E.t0 then return end
		for _, f in { { tag .. "_guns.txt", E.gunsText }, { tag .. "_enemies.txt", E.enemiesText }, { tag .. "_combat.txt", E.combatText }, { tag .. "_mission.txt", E.missionText } } do
			local ok, txt = X.build(f[2])
			if ok and txt then
				local okW, eW = pcall(writefile, f[1], txt)
				if not okW then note[#note + 1] = f[1] .. ": " .. tostring(eW) end
			else
				note[#note + 1] = f[1] .. ": " .. tostring(txt)
				pcall(writefile, (string.gsub(f[1], "%.txt$", "_error.txt")), "-- the write-up failed: " .. tostring(txt))
			end
		end
	end
end

-- (3.20) Strike / Chaos adapters --------------------------------------------------------------------------------------
-- a named effect call (Strike's Visuals:DoEffect / its Visuals remote, Chaos' newEffect packet...): an EFFECT event
function X.namedFx(module, name, args, via)
	if Rec.state == "idle" then return end
	name = tostring(name or "?")
	local function charOf(v)
		if typeof(v) ~= "Instance" then return nil end
		if v:IsA("Player") then return v.Character end
		return chOf(v)
	end
	local who, vics, seen = nil, {}, {}
	local function scan(v, d)
		if typeof(v) == "Instance" then
			local c = charOf(v)
			if c then
				if not who then who = c
				elseif c ~= who and not seen[c] then seen[c] = true vics[#vics + 1] = c end
			end
		elseif type(v) == "table" and d < 2 then
			for _, x in pairs(v) do scan(x, d + 1) end
		end
	end
	for i = 1, (args.n or #args) do scan(args[i], 0) end
	who = who or me()
	if who ~= me() and not inScope(who) then
		local aboutMe = false
		for _, c in pairs(vics) do if c == me() then aboutMe = true end end
		if not aboutMe then return end
	end
	if who == me() then for _, c in pairs(vics) do markV(c, "effect") end end
	if Rec.state == "armed" and who == me() and C.StartOnFx and not X.TSBQUIET[name] then startRec("effect " .. name, "startup") end
	local o = {}
	for i = 1, (args.n or #args) do o[#o + 1] = ser(args[i]) end
	local vnames
	if #vics > 0 then
		vnames = {}
		for _, c in pairs(vics) do vnames[#vnames + 1] = wname(c) end
	end
	log("EFFECT", who, "▶ " .. module .. "." .. name .. (via == "local" and "  (fired by the game here)" or "  (from the server)") ..
		(vnames and ("  → " .. table.concat(vnames, ", ")) or "") .. "  (" .. string.sub(table.concat(o, ", "), 1, 300) .. ")",
		{ module = module, func = name, via = via, args = args, n = args.n, full = X.full and X.full(args) or nil, victims = vnames })
end

-- Strike: its effects run through Trinity("Visuals"):DoEffect(name, ...) - the server's through Remotes.Visuals, your
-- own moves' locally; bodies move with Remotes.BodyMover
function X.strikeHooks()
	local rm = REP:FindFirstChild("Remotes")
	-- (3.34) its movers: the server's Remotes.BodyMover ({ Type = Velocity / Gyro / Position, Properties = { Velocity,
	-- RelativeVelocity, MaxForce, Duration, LerpDuration, LerpGoal, ScaleRange, MinScale, ScaleDelay... }, Parent }) and
	-- the ones its own scripts make (Modules.Core.BodyMover.new(Type, props)) - movement, in full
	GAME.remoteFn = GAME.remoteFn or {}
	local bm = rm and rm:FindFirstChild("BodyMover")
	if bm and bm:IsA("RemoteEvent") then
		GAME.remoteFn[bm] = function(l, n)
			local p = l[1]
			local lab = "BodyMover"
			if type(p) == "table" then lab = "BodyMover " .. tostring(p.Type or "?") end
			return X.pktLog(lab, { n = n, table.unpack(l, 1, n) }, "VELOCITY", "Remotes.")
		end
	end
	task.spawn(function()
		-- (the same table its scripts get: Trinity("BodyMover"); else the module itself)
		local ok, M = pcall(function() return require(REP:WaitForChild("Trinity", 20))("BodyMover") end)
		if not (ok and type(M) == "table") then
			local core = REP:FindFirstChild("Modules") and REP.Modules:FindFirstChild("Core")
			local mm = core and core:FindFirstChild("BodyMover")
			if mm and mm:IsA("ModuleScript") then ok, M = pcall(require, mm) end
		end
		if GENV.__MoveLogger ~= Self then return end
		if not ok or type(M) ~= "table" or type(M.new) ~= "function" or X.strikeMoverWrapped then return end
		local orig = M.new
		local function wrapped(typ, props, ...)
			if Rec.state ~= "idle" then
				pcall(X.pktLog, "BodyMover.new " .. tostring(typ), { n = 2, typ, props }, "VELOCITY", "local ")
			end
			return orig(typ, props, ...)
		end
		X.strikeMoverWrapped = wrapped
		M.new = wrapped
		local prev = Self.strikeRestore
		Self.strikeRestore = function() if prev then pcall(prev) end if M.new == wrapped then M.new = orig end end
	end)
	local vis = rm and rm:FindFirstChild("Visuals")
	if vis and vis:IsA("RemoteEvent") then
		GAME.namedRemote = GAME.namedRemote or {}
		GAME.namedRemote[vis] = "Visuals"
	end
	task.spawn(function()
		local ok, V = pcall(function() return require(REP:WaitForChild("Trinity"))("Visuals") end)
		if not ok or type(V) ~= "table" or GENV.__MoveLogger ~= Self then return end
		local orig = V.DoEffect
		if type(orig) ~= "function" or X.strikeWrapped then return end
		local function wrapped(self, name, ...)
			if Rec.state ~= "idle" then
				local a = table.pack(...)
				local ok2, e = pcall(X.namedFx, "Visuals", name, a, "local")
				if not ok2 and C.Debug then warn("[ML] DoEffect: " .. tostring(e)) end
			end
			return orig(self, name, ...)
		end
		X.strikeWrapped = wrapped
		V.DoEffect = wrapped
		local prev = Self.strikeRestore
		Self.strikeRestore = function() if prev then pcall(prev) end if V.DoEffect == wrapped then V.DoEffect = orig end end
	end)
end

-- Chaos: everything goes through Packet (one buffer remote) - its packets are listened to here, decoded by the game's
-- own Packet: newEffect / clientNewEffect (named effects), movers, character animations / teleports / anchoring,
-- camera shakes, cooldowns, knockback, grabs - each logged under its packet's name
X.CHAOSFX = { newEffect = true, clientNewEffect = true }
X.CHAOSMOVE = { createMover = true, setMoverDirection = true, setMoverProperty = true, destroyMover = true, tweenMoverProperty = true, newKnockback = true,
	-- (3.34) its Character packets (Remotes.Character): bodies set by the server
	characterTeleport = true, characterAnchored = true, characterPlatformStand = true, characterAutoRotate = true, characterWalkSpeedChanged = true,
	characterJumpHeightChanged = true, characterSetCollisionGroup = true, characterSetCanCollide = true,
	["Character.teleport"] = true, ["Character.anchored"] = true, ["Character.platformStand"] = true, ["Character.autoRotate"] = true,
	["Character.walkSpeedChanged"] = true, ["Character.jumpHeightChanged"] = true, ["Character.setCollisionGroup"] = true, ["Character.setCanCollide"] = true,
	["Knockback.new"] = true }
function X.chaosHooks()
	task.spawn(function()
		pcall(function() X.chaosCU = require(REP:WaitForChild("Shared", 20).Modules.Game.CharacterUtils) end)
	end)
	task.spawn(function()
		local rm = REP:WaitForChild("Remotes", 20)
		if not rm or GENV.__MoveLogger ~= Self then return end
		local n = 0
		for _, m in pairs(rm:GetChildren()) do
			if m:IsA("ModuleScript") then
				local ok, mod = pcall(require, m)
				if ok and type(mod) == "table" then
					for key, pk in pairs(mod) do
						local ev = type(pk) == "table" and rawget(pk, "OnClientEvent")
						if ev == nil and type(pk) == "table" then pcall(function() ev = pk.OnClientEvent end) end
						if ev and (typeof(ev) == "RBXScriptSignal" or (type(ev) == "table" and ev.Connect)) then
							local pname = (type(pk) == "table" and (rawget(pk, "Name") or rawget(pk, "name"))) or (m.Name .. "." .. tostring(key))
							pcall(function()
								ev:Connect(function(...)
									if Rec.state == "idle" then return end
									local a = table.pack(...)
									local ok2, e = pcall(function()
										if X.CHAOSFX[pname] then
											local args = { n = a.n - 1 }
											for i = 2, a.n do args[i - 1] = a[i] end
											X.namedFx("Effect", a[1], args, "server")
										else
											local o = {}
											for i = 1, a.n do o[i] = ser(a[i]) end
											local cat = X.CHAOSMOVE[pname] and "VELOCITY" or "REMOTE"
											-- (3.34) its packets name characters by number (CharacterUtils ids): which one it is
											local sa = { table.unpack(a, 1, a.n) }
											if type(a[1]) == "number" and X.chaosCU then
												local okM, mdl = pcall(X.chaosCU.GetModelFromId, X.chaosCU, a[1])
												if okM and typeof(mdl) == "Instance" then
													sa[1] = mdl
													o[1] = "<" .. (isMe(mdl) and "YOU" or mdl.Name) .. " #" .. tostring(a[1]) .. ">"
												end
											end
											local s = rSubj(sa)
											if s and s ~= me() and not inScope(s) then return end
											log(cat, s, "⇠ " .. pname .. " " .. string.sub(table.concat(o, ", "), 1, 400),
												{ remote = "Packet." .. pname, label = pname, args = a, n = a.n, packet = true })
										end
									end)
									if not ok2 and C.Debug then warn("[ML] packet " .. tostring(pname) .. ": " .. tostring(e)) end
								end)
								n = n + 1
							end)
						end
					end
				end
			end
		end
		X.chaosPackets = n
	end)
end


-- (3.35) Kage ------------------------------------------------------------------------------------------------------------
-- Same framework as Chaos (Packet over one buffer remote, ReplicatedStorage.Remotes.* = modules of packets), its own
-- game: characters are numbered (CharacterUtils:GetModelFromId), effects are Shared.Effects/<path> run by Effect.new
-- (the server's) / Effect.Send (your own moves: run here, then sent), velocities through Shared.Modules.Utilities.Velocity
-- (the server sends the owner newKnockback(id, part, fn, data) → Velocity[fn](part, data)), movers by number (yours)
X.KAGEMOVE = { createMover = true, setMoverDirection = true, setMoverProperty = true, destroyMover = true, tweenMoverProperty = true,
	startGrab = true, endGrab = true, startSwirl = true, endSwirl = true, void = true, cancelDash = true,
	characterTeleport = true, characterAnchored = true, characterPlatformStand = true, characterAutoRotate = true,
	characterWalkSpeedChanged = true, characterJumpHeightChanged = true, characterSetCollisionGroup = true, characterSetCanCollide = true,
	startAirCombat = true, stopAirCombat = true, updateAirCombat = true, resetAirCombat = true, airCombatDestroyed = true }
X.KAGEHIT = { characterHealthChanged = true, playerDied = true, npcSetPercentUI = true, npcSetStunUI = true, killDeathPlay = true }
X.KAGECAM = { cameraShake = true, mouselock = true, pitchlock = true, cinematic = true, toggleUI = true }
X.KAGESTATE = { setState = true, setAttribute = true, addAttribute = true, removeAttribute = true, setModifier = true, combatSetUse = true,
	combatCancelActiveMoves = true, characterStateChanged = true, switchMoveset = true, switchAssist = true }
-- (named effects that aren't Effect.new: rocks, destruction, skill shouts, armor glow)
X.KAGEFXP = { rock = "Rock", procesDestuction = "Destruction", barrierDestruction = "Destruction", passBarrierDestruction = "Destruction",
	skillShoutPlay = "SkillShout", combatSetArmorGlow = "ArmorGlow" }
X.KAGEQUIET = { playerPing = true, chronoTickChanged = true, analyticsStep = true, updateLeaderboard = true, settingsSync = true, settingsRequest = true,
	emoteDataUpdate = true, emoteRequestSync = true, outfitSync = true, outfitRequest = true, psSync = true, psRequest = true, vipSync = true, vipRequest = true,
	killDeathSync = true, killDeathRequest = true, skillShoutSync = true, skillShoutRequest = true, chakraSync = true, chakraRequest = true,
	mobileLayoutSync = true, mobileLayoutRequest = true, cloudSetActive = true, giftPurchaseStatus = true, SystemMessage = true, accessoryReady = true,
	assistCache = true, getOwnedAssists = true, characterPrepareAnimations = true, playerLoaded = true, syncDestruction = true }
-- (which arguments are character numbers)
X.KAGEIDS = { newKnockback = { 1 }, startGrab = { 1, 2 }, startSwirl = { 1 }, void = { 1 }, playerDied = { 1 }, killDeathPlay = { 1 }, skillShoutPlay = { 1 },
	npcSetStunUI = { 1 }, npcSetPercentUI = { 1 }, sharinganReadSlot = { 1 }, sharinganReadClear = { 1 } }
-- (the effect data's character fields: whose it is, and whom it's on)
X.KAGEOWN = { "ownerId", "characterId", "id", "owner", "character", "userId", "attackerId", "casterId", "caster" }
X.KAGEVIC = { "victimId", "targetId", "assistId", "victim", "target" }
X.KAGEVICS = { "victims", "targets", "hits", "ids", "victimIds", "targetIds" }
function X.kageModel(id)
	if typeof(id) == "Instance" then return chOf(id) or id end
	if type(id) ~= "number" or id ~= math.floor(id) or id < 0 then return nil end
	if not X.kageCU then return nil end
	local ok, m = pcall(X.kageCU.GetModelFromId, X.kageCU, id)
	if ok and typeof(m) == "Instance" then return m end
	return nil
end
function X.kageName(m, id)
	return "<" .. (isMe(m) and "YOU" or m.Name) .. " #" .. tostring(id) .. ">"
end
-- an effect's data → { owner, data, victims }: the characters its numbers are
function X.kageFxArgs(data)
	local owner, vics, seen = nil, {}, {}
	local function vic(v)
		local m = X.kageModel(v)
		if m and m ~= owner and not seen[m] then seen[m] = true vics[#vics + 1] = m end
	end
	if type(data) == "number" or typeof(data) == "Instance" then
		owner = X.kageModel(data)
	elseif type(data) == "table" then
		for _, k in X.KAGEOWN do
			if owner == nil and rawget(data, k) ~= nil then owner = X.kageModel(rawget(data, k)) end
		end
		for _, k in X.KAGEVIC do if rawget(data, k) ~= nil then vic(rawget(data, k)) end end
		for _, k in X.KAGEVICS do
			local l = rawget(data, k)
			if type(l) == "table" then for _, x in pairs(l) do vic(x) end end
		end
	end
	return { n = 3, owner, data, #vics > 0 and vics or nil }
end
-- your moves by number (the move packets carry its id): its name in your moveset
function X.kageMoveName(id)
	if type(id) ~= "number" then return nil end
	local e = X.kageEntity and X.kageEntity()
	local ms = e and e.moveset
	if type(ms) ~= "table" then return nil end
	for _, t in { ms.baseMoves, ms.awakenMoves, ms.coreMoves, ms.sharedMoves } do
		if type(t) == "table" then
			for k, v in pairs(t) do
				if type(v) == "table" and rawget(v, "id") == id then return tostring(k) end
			end
		end
	end
	return nil
end
function X.kageHooks()
	X.kageEntity = function()
		local ok, e = pcall(function() return require(REP.Shared.Modules.Game.getEntity)(LP) end)
		return ok and e or nil
	end
	task.spawn(function()
		pcall(function() X.kageCU = require(REP:WaitForChild("Shared", 20).Modules.Game.CharacterUtils) end)
	end)
	local rm = REP:FindFirstChild("Remotes")
	-- its plain remotes: the Packet library's own buffer remote and the position streams are noise; ragdoll / debris named
	GAME.remoteFn = GAME.remoteFn or {}
	local function silent() end
	pcall(function()
		local pk = REP.Packages.Packet
		for _, d in pk:GetDescendants() do
			if d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" then GAME.remoteFn[d] = silent end
		end
	end)
	for _, n in { "Replicate", "MovementState", "ChronoClient", "ChronoServer" } do
		local r = rm and rm:FindFirstChild(n)
		if r then GAME.remoteFn[r] = silent end
	end
	pcall(function()
		local vx = rm:FindFirstChild("Voxel")
		for _, n in { "UpdateDebris", "UpdateTimestep" } do
			local r = vx and vx:FindFirstChild(n)
			if r then GAME.remoteFn[r] = silent end
		end
		for _, n in { "CreateDebris", "DeleteDebris" } do
			local r = vx and vx:FindFirstChild(n)
			if r then GAME.remoteFn[r] = function(l, n2) X.namedFx("Voxel", r.Name, { n = n2, table.unpack(l, 1, n2) }, "server") end end
		end
	end)
	local rg = rm and rm:FindFirstChild("Ragdoll")
	if rg then
		GAME.remoteFn[rg] = function(l, n)
			local m = X.kageModel(l[1])
			local a = { n = n, table.unpack(l, 1, n) }
			if m then a[1] = m end
			return X.pktLog("Ragdoll", a, "VELOCITY", "Remotes.")
		end
	end
	-- every packet the server sends
	task.spawn(function()
		local rmw = REP:WaitForChild("Remotes", 20)
		if not rmw or GENV.__MoveLogger ~= Self then return end
		local n, wrapped = 0, {}
		for _, m in pairs(rmw:GetChildren()) do
			if m:IsA("ModuleScript") then
				local ok, mod = pcall(require, m)
				-- (a module that IS one packet: Rock, ChronoTickChanged)
				if ok and type(mod) == "table" and rawget(mod, "Name") and rawget(mod, "Reads") then mod = { [m.Name] = mod } end
				if ok and type(mod) == "table" then
					for key, pk in pairs(mod) do
						local ev = type(pk) == "table" and rawget(pk, "OnClientEvent")
						local pname = (type(pk) == "table" and rawget(pk, "Name")) or (m.Name .. "." .. tostring(key))
						if ev and type(ev) == "table" and ev.Connect and not X.KAGEQUIET[pname] then
							pcall(function()
								ev:Connect(function(...)
									if Rec.state == "idle" then return end
									local a = table.pack(...)
									local ok2, e = pcall(X.kagePacket, pname, a)
									if not ok2 and C.Debug then warn("[ML] Kage packet " .. tostring(pname) .. ": " .. tostring(e)) end
								end)
								n = n + 1
							end)
						end
						-- what you send it (your inputs - their exact times; moveInput starts an armed recording)
						if type(pk) == "table" and rawget(pk, "Name") and not X.KAGEQUIET[pname] and rawget(pk, "Fire") == nil then
							local orig = pk.Fire
							if type(orig) == "function" then
								local function wfire(self2, ...)
									if Rec.state ~= "idle" and GENV.__MoveLogger == Self then pcall(X.kageOut, pname, table.pack(...)) end
									return orig(self2, ...)
								end
								rawset(pk, "Fire", wfire)
								wrapped[#wrapped + 1] = { pk, wfire }
							end
						end
					end
				end
			end
		end
		X.kagePackets = n
		local prev = Self.kageRestore
		Self.kageRestore = function()
			if prev then pcall(prev) end
			for _, w in wrapped do if rawget(w[1], "Fire") == w[2] then rawset(w[1], "Fire", nil) end end
		end
	end)
	-- your own moves' effects: Effect.Send (run here, then sent to the server for everyone else)
	task.spawn(function()
		local ok, E = pcall(function() return require(REP:WaitForChild("Shared", 20):WaitForChild("Services", 20):WaitForChild("Effect", 20)) end)
		if GENV.__MoveLogger ~= Self or not ok or type(E) ~= "table" or type(E.Send) ~= "function" then return end
		local orig = E.Send
		local function wrapped(self2, path, data, ...)
			if Rec.state ~= "idle" then
				pcall(function() X.namedFx("Effect", tostring(path), X.kageFxArgs(data), "local") end)
			end
			return orig(self2, path, data, ...)
		end
		E.Send = wrapped
		local prev = Self.kageRestore
		Self.kageRestore = function() if prev then pcall(prev) end if E.Send == wrapped then E.Send = orig end end
	end)
	-- every velocity its Velocity module applies here: the server's knockbacks (newKnockback → Velocity[fn]) and the ones
	-- its effects run - with all their settings, on whose body
	task.spawn(function()
		local ok, V = pcall(function()
			return require(REP:WaitForChild("Shared", 20):WaitForChild("Modules", 20):WaitForChild("Utilities", 20):WaitForChild("Velocity", 20))
		end)
		if GENV.__MoveLogger ~= Self or not ok or type(V) ~= "table" then return end
		local done = {}
		for _, fname in { "ApplyImpulse", "ApplyForceToPart", "SmoothForce", "SmoothVectorForce", "EternalSmoothForce", "AlignPosition",
			"BodyForce", "ClearForces", "ClearForceWithName" } do
			local orig = rawget(V, fname)
			if type(orig) == "function" then
				local function wrapped(part, data, ...)
					if Rec.state ~= "idle" then
						pcall(function()
							local who = typeof(part) == "Instance" and chOf(part) or nil
							if who and who ~= me() and not inScope(who) then return end
							local fromKb = X.kageKb and (os.clock() - X.kageKb.t) < 0.05 and X.kageKb.fn == fname
							local a = { n = 2, typeof(part) == "Instance" and part.Name or part, data }
							X.kageVelocity = (X.kageVelocity or 0) + 1
							log("VELOCITY", who or me(), "⇠ Velocity." .. fname .. (fromKb and "  (the server's knockback)" or "  (run here)") ..
								" on " .. (who and (isMe(who) and "YOU" or who.Name) or "?") .. "." .. tostring(a[1]) .. " " .. string.sub(ser(data), 1, 400),
								{ remote = "Velocity." .. fname, label = fname, args = a, n = 2, packet = true, full = X.full and X.full(a) or nil,
									server = fromKb or nil })
						end)
					end
					return orig(part, data, ...)
				end
				V[fname] = wrapped
				done[#done + 1] = { fname, orig, wrapped }
			end
		end
		local prev = Self.kageRestore
		Self.kageRestore = function()
			if prev then pcall(prev) end
			for _, d in done do if V[d[1]] == d[3] then V[d[1]] = d[2] end end
		end
	end)
end
-- one packet from the server
function X.kagePacket(pname, a)
	if X.KAGEFXP[pname] or pname == "newEffect" or pname == "clientNewEffect" then
		if pname == "newEffect" or pname == "clientNewEffect" then
			return X.namedFx("Effect", tostring(a[1]), X.kageFxArgs(a[2]), "server")
		end
		local args = { n = a.n }
		for i = 1, a.n do args[i] = a[i] end
		local own = X.kageFxArgs(type(a[2]) == "table" and a[2] or a[1])
		if own[1] then table.insert(args, 1, own[1]) args.n = args.n + 1 end
		return X.namedFx(X.KAGEFXP[pname], pname == "rock" and tostring(a[1]) or pname, args, "server")
	end
	-- (the velocity it's about to apply: the Velocity wrapper below says it was the server's)
	if pname == "newKnockback" then X.kageKb = { t = os.clock(), fn = a[3] } end
	local cat = (X.KAGEMOVE[pname] and "VELOCITY") or (pname == "newKnockback" and "VELOCITY") or (X.KAGEHIT[pname] and "HIT") or
		(X.KAGECAM[pname] and "CAMERA") or (X.KAGESTATE[pname] and "STATE") or "REMOTE"
	local o, sa = {}, { table.unpack(a, 1, a.n) }
	for i = 1, a.n do o[i] = ser(a[i]) end
	-- (its characters are numbers: which ones they are)
	local idx = X.KAGEIDS[pname]
	if not idx and (string.sub(pname, 1, 9) == "character" or pname == "createCharacter" or pname == "destroyCharacter") then idx = { 1 } end
	for _, i in idx or {} do
		local m = X.kageModel(a[i])
		if m then sa[i] = m o[i] = X.kageName(m, a[i]) end
	end
	-- (movers, combat, cooldowns, states and moves name your own entity: you)
	local mine = (string.find(pname, "Mover", 1, true) or string.sub(pname, 1, 6) == "combat" or string.find(pname, "ooldown", 1, true) or
		pname == "setState" or string.sub(pname, 1, 4) == "move" or pname == "switchMoveset" or pname == "switchAssist" or string.find(pname, "Attribute", 1, true)
		or pname == "setModifier" or string.find(pname, "AirCombat", 1, true)) and true or false
	-- (a move's number: its name)
	local extra = ""
	if string.sub(pname, 1, 4) == "move" or string.find(pname, "ooldown", 1, true) then
		local mn = X.kageMoveName(a[2])
		if mn then extra = "  [" .. mn .. "]" end
	end
	if pname == "characterPlayAnimation" or pname == "characterAdjustAnimation" then
		extra = extra .. "  (anim " .. tostring(a[2]) .. ", speed " .. tostring(a[3]) .. ", fade " .. tostring(a[4]) .. ", weight " .. tostring(a[5]) .. ", time " .. tostring(a[6]) .. ")"
	elseif pname == "characterStopAnimation" then
		extra = extra .. "  (anim " .. tostring(a[2]) .. ", fade " .. tostring(a[3]) .. ")"
	elseif pname == "startGrab" then
		extra = extra .. "  (grab " .. tostring(a[3]) .. ": on their " .. tostring(a[5]) .. ", offset " .. ser(a[4]) .. ", no smoothing " .. tostring(a[6]) .. ")"
	elseif pname == "addCooldown" then
		extra = extra .. "  (" .. tostring(a[3]) .. ": " .. tostring(a[4]) .. "s)"
	end
	local s = mine and me() or rSubj(sa)
	if s and s ~= me() and not inScope(s) then return end
	if cat == "HIT" and s and s ~= me() then markV(s, "hit") end
	log(cat, s, "⇠ " .. pname .. extra .. " " .. string.sub(table.concat(o, ", "), 1, 400),
		{ remote = "Packet." .. pname, label = pname, args = a, n = a.n, packet = true, full = X.full and X.full(a) or nil })
end
-- one packet you send
function X.kageOut(pname, a)
	if Rec.state == "idle" then return end
	local o = {}
	for i = 1, a.n do o[i] = ser(a[i]) end
	local extra = ""
	if pname == "moveInput" or pname == "moveCustom" or pname == "moveHit" or pname == "moveAttack" then
		local mn = X.kageMoveName(pname == "moveInput" and a[2] or a[2])
		if mn then extra = "  [" .. mn .. "]" end
		if pname == "moveInput" and a[1] == true and Rec.state == "armed" then startRec("you pressed " .. (mn or ("move #" .. tostring(a[2]))), "startup") end
	end
	local cat = (pname == "moveHit") and "HIT" or "INPUT"
	log(cat, me(), "⇢ you sent " .. pname .. extra .. " " .. string.sub(table.concat(o, ", "), 1, 400),
		{ remote = "Packet." .. pname, label = pname, args = a, n = a.n, outgoing = true, method = "Fire", full = X.full and X.full(a) or nil })
end


-- (3.22) ZBG / RED adapters ---------------------------------------------------------------------------------------------
-- a packet / channel message that isn't a named effect: logged under its own name (VELOCITY for the movers, REMOTE
-- otherwise), only when it's about you or someone in scope
function X.pktLog(pname, a, cat, prefix)
	if Rec.state == "idle" then return end
	local o = {}
	for i = 1, a.n do o[i] = ser(a[i]) end
	local s = rSubj({ table.unpack(a, 1, a.n) })
	if s and s ~= me() and not inScope(s) then return end
	if s and s ~= me() then markV(s, "remote") end
	log(cat or "REMOTE", s, "⇠ " .. (prefix or "") .. pname .. " " .. string.sub(table.concat(o, ", "), 1, 400),
		{ remote = (prefix or "Packet.") .. pname, label = pname, args = a, n = a.n, packet = true })
end

-- ZBG: its server effects come through ReplicatedStorage.RemoteEvents.ReplicationRequest ({Type = ..., ...} - the
-- Replication script's Effects(), "RequireStraight" = Modules[ModuleName].Engage) and the Network module's channels
-- (RemoteEvents in Modules.Networking.Network.Channels named by their ChannelName attribute): VFX = ClientEffectHandler
-- (_Cache[Module][Effect](Caster, Data, ServerCall)), Combat (knockback), Ragdoll, Environment, Action,
-- ReplicateProjectile; the projectile replication also runs ClientEffectHandler.Execute here (logged as local)
X.ZBGMOVE = { Combat = true, Ragdoll = true }
X.ZBGQUIET = { Fetch = true }
function X.zbgHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	local rr = REP:FindFirstChild("RemoteEvents") and REP.RemoteEvents:FindFirstChild("ReplicationRequest")
	if rr then
		GAME.remoteFn[rr] = function(l, n)
			local t = l[1]
			if type(t) ~= "table" then return X.pktLog("ReplicationRequest", { n = n, table.unpack(l, 1, n) }, "REMOTE", "") end
			local nm = tostring(t.Type or "?")
			if nm == "RequireStraight" and t.ModuleName then nm = "RequireStraight:" .. tostring(t.ModuleName) end
			if t.Type == "AnimationRequest" or t.Type == "HitAnimationRequest" then
				return X.pktLog(nm, { n = 1, t }, "REMOTE", "Replication.")
			end
			return X.namedFx("Replication", nm, { n = 1, t }, "server")
		end
	end
	local function channel(re)
		if not (re:IsA("RemoteEvent") or re:IsA("UnreliableRemoteEvent")) then return end
		GAME.remoteFn[re] = function(l, n)
			local cn = tostring(re:GetAttribute("ChannelName") or re.Name)
			local data = l[1]
			if data == "Raw" or X.ZBGQUIET[cn] then return end
			if cn == "VFX" and type(data) == "table" then
				return X.namedFx(tostring(data.Module or "VFX"), data.Effect, { n = 3, data.Caster, data.Data, data.ServerCall }, "server")
			end
			return X.pktLog(cn, { n = 1, data }, X.ZBGMOVE[cn] and "VELOCITY" or "REMOTE", "Network.")
		end
	end
	task.spawn(function()
		local net = REP:WaitForChild("Modules", 20)
		net = net and net:WaitForChild("Networking", 20)
		net = net and net:WaitForChild("Network", 20)
		local ch = net and net:WaitForChild("Channels", 20)
		if not ch or GENV.__MoveLogger ~= Self then return end
		for _, re in ch:GetChildren() do channel(re) end
		ch.ChildAdded:Connect(channel)
	end)
	-- (the effects the game runs here itself: ClientEffectHandler.Execute is looked up on its table each call)
	task.spawn(function()
		local ps = LP:WaitForChild("PlayerScripts", 20)
		local rep = ps and ps:WaitForChild("Replication", 20)
		local ceh = rep and rep:WaitForChild("ClientEffectHandler", 20)
		if not ceh or GENV.__MoveLogger ~= Self then return end
		local ok, M = pcall(require, ceh)
		if not ok or type(M) ~= "table" or type(M.Execute) ~= "function" or X.zbgWrapped then return end
		local orig = M.Execute
		local function wrapped(p, ...)
			if Rec.state ~= "idle" and type(p) == "table" then
				local ok2, e = pcall(X.namedFx, tostring(p.Module or "VFX"), p.Effect, { n = 3, p.Caster, p.Data, p.ServerCall }, "local")
				if not ok2 and C.Debug then warn("[ML] zbg Execute: " .. tostring(e)) end
			end
			return orig(p, ...)
		end
		X.zbgWrapped = wrapped
		M.Execute = wrapped
		Self.zbgRestore = function() if M.Execute == wrapped then M.Execute = orig end end
	end)
end

-- RED: a first-person game - your own swings / shots / parries animate a viewmodel in the camera (not your character),
-- the third-person body other people see is a rig with its own 3P_ animations, characters live in workspace.Entities,
-- and its client is obfuscated, so everything is read from the network (its Packet library: Assets.ModuleScripts.Packets
-- over Assets.RemoteEvents.Main, decoded by the game's own Packet - PlayVFX / sendVFX as named EFFECT calls, PlaySound,
-- ApplyVelocity / MovementCommand as VELOCITY, gun fire / hits / damage / parries, other entities' replicated
-- messages) and from the instances (viewmodel animations, effects pinned to the camera, SkinVFX's kill / slash effects)
X.REDFX = { PlayVFX = "VFX", sendVFX = "VFX", cidAtomicPlay = "CidAtomic" }
X.REDMOVE = { ApplyVelocity = true, MovementCommand = true, repelFromLocation = true, addBoost = true, movementTech = true }
X.REDQUIET = { calculateRTT = true, JointRotation = true, Sanity = true, DroneMotion = true, spectateFirstPersonLook = true,
	spectateFirstPersonHud = true, Interaction = true, reportLifeActivity = true, client_ack = true, isLoaded = true }
X.REDCOMBAT = { confirmGunFire = true, confirmHit = true, confirmDamage = true, confirmParry = true, meleeParried = true, onDamaged = true,
	addShotIndicator = true, removeShotIndicator = true, verifyParry = true, parryFatigued = true, confirmBreaking = true, confirmDeath = true,
	impactFilled = true, addClarity = true, addDistortion = true }
function X.redPacket(pname, a)
	if Rec.state == "idle" or X.REDQUIET[pname] then return end
	local fx = X.REDFX[pname]
	if fx then
		local args = { n = math.max(0, a.n - 1) }
		for i = 2, a.n do args[i - 1] = a[i] end
		return X.namedFx(fx, a[1], args, "server")
	end
	if pname == "PlaySound" then
		local args = { n = math.max(0, a.n - 1) }
		for i = 2, a.n do args[i - 1] = a[i] end
		return X.namedFx("Sound", a[1], args, "server")
	end
	if pname == "replicateEntity" or pname == "sendReplicatedMessage" then
		-- (another entity's action, as the server tells everyone: its name from the message)
		local msg = a[2]
		local nm = type(msg) == "table" and (msg.Type or msg.type or msg.Action or msg.action or msg.Name or msg.name or msg[1]) or msg
		return X.namedFx("Entity", pname .. ":" .. tostring(nm or "?"), { n = a.n, table.unpack(a, 1, a.n) }, "server")
	end
	X.pktLog(pname, a, X.REDMOVE[pname] and "VELOCITY" or (X.REDCOMBAT[pname] and "HIT" or "REMOTE"), "Packet.")
end
function X.redHooks()
	GAME.remoteFn = GAME.remoteFn or {}
	local am = REP:FindFirstChild("Assets")
	local main = am and am:FindFirstChild("RemoteEvents") and am.RemoteEvents:FindFirstChild("Main")
	-- (its raw buffer isn't logged as well: the packets below are the same messages, decoded)
	if main then GAME.remoteFn[main] = function() end end
	task.spawn(function()
		local ms = am and am:WaitForChild("ModuleScripts", 20)
		local pm = ms and ms:WaitForChild("Packets", 20)
		if not pm or GENV.__MoveLogger ~= Self then return end
		for _, u in pm:GetChildren() do
			if u:IsA("UnreliableRemoteEvent") then GAME.remoteFn[u] = function() end end
		end
		local ok, mod = pcall(require, pm)
		if not ok or type(mod) ~= "table" then X.redPackets = "couldn't load its Packets: " .. tostring(mod) return end
		X.redPk = mod
		local n = 0
		local function listen(key, pk)
			local ev = type(pk) == "table" and rawget(pk, "OnClientEvent")
			if ev == nil and type(pk) == "table" then pcall(function() ev = pk.OnClientEvent end) end
			if not (ev and (typeof(ev) == "RBXScriptSignal" or (type(ev) == "table" and ev.Connect))) then return end
			local pname = tostring(rawget(pk, "Name") or key)
			pcall(function()
				ev:Connect(function(...)
					if Rec.state == "idle" then return end
					local a = table.pack(...)
					local ok2, e = pcall(X.redPacket, pname, a)
					if not ok2 and C.Debug then warn("[ML] RED packet " .. pname .. ": " .. tostring(e)) end
				end)
				n = n + 1
			end)
		end
		for k, pk in pairs(mod) do
			if k == "unreliablePackets" and type(pk) == "table" then
				for k2, pk2 in pairs(pk) do listen(k2, pk2) end
			else
				listen(k, pk)
			end
		end
		X.redPackets = n
		-- (3.22, setting "RED: your own packets") what you send: the game's own Packets table, if it lives here (its
		-- client may run in an Actor - then only what comes back is seen)
		if C.RedOwn and typeof(getgc) == "function" then
			local game_ = nil
			pcall(function()
				for _, t in getgc(true) do
					if type(t) == "table" and t ~= mod and rawget(t, "Hitreg") ~= nil and rawget(t, "playVFX") ~= nil then game_ = t break end
				end
			end)
			if game_ then
				local w = 0
				for k, pk in pairs(game_) do
					if type(pk) == "table" and k ~= "unreliablePackets" and not X.REDQUIET[tostring(rawget(pk, "Name") or k)] then
						local f = pk.Fire
						if type(f) == "function" then
							local pname = tostring(rawget(pk, "Name") or k)
							rawset(pk, "Fire", function(self, ...)
								if Rec.state ~= "idle" then
									local a = table.pack(...)
									pcall(function()
										local o = {}
										for i = 1, a.n do o[i] = ser(a[i]) end
										if Rec.state == "armed" and C.StartOnRemote then startRec("packet " .. pname, "startup") end
										log("INPUT", me(), "⇢ you sent " .. pname .. " " .. string.sub(table.concat(o, ", "), 1, 300), { remote = "Packet." .. pname, label = pname, args = a, n = a.n, sent = true })
									end)
								end
								return f(self, ...)
							end)
							w = w + 1
						end
					end
				end
				X.redOwn = w
			else
				X.redOwn = "its Packets table isn't in this script's VM (Actor) - only what the server sends back is logged"
			end
		end
	end)
	-- (SkinVFX: kill effects / wideslashes, called by name - wrapped, if the game shares this copy)
	task.spawn(function()
		local ms = am and am:WaitForChild("ModuleScripts", 20)
		local sv = ms and ms:WaitForChild("SkinVFX", 20)
		if not sv or GENV.__MoveLogger ~= Self then return end
		local ok, V = pcall(require, sv)
		if not ok or type(V) ~= "table" or X.redSkinWrapped then return end
		X.redSkinWrapped = true
		local origs = {}
		for k, f in pairs(V) do
			if type(f) == "function" then
				origs[k] = f
				V[k] = function(...)
					if Rec.state ~= "idle" then
						local a = table.pack(...)
						local nm = k
						if k == "play" and type(a[1]) == "string" then nm = "play:" .. a[1] end
						pcall(X.namedFx, "SkinVFX", nm, a, "local")
					end
					return f(...)
				end
			end
		end
		Self.redRestore = function() for k, f in pairs(origs) do pcall(function() V[k] = f end) end end
	end)
	-- (the viewmodel: every Animator under the camera plays your first-person animations)
	local function watchCam()
		local cam = workspace.CurrentCamera
		if cam then pcall(X.vmWatch, cam) end
	end
	watchCam()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCam)
end
X.vmSeen = setmetatable({}, { __mode = "k" })
X.vmCams = setmetatable({}, { __mode = "k" })
function X.vmWatch(cam)
	if X.vmCams[cam] then return end
	X.vmCams[cam] = true
	local function hostOf(an)
		local m = an:FindFirstAncestorOfClass("Model")
		while m and m.Parent ~= cam and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
		return m or an.Parent
	end
	local function hookAn(an)
		if X.vmSeen[an] then return end
		X.vmSeen[an] = true
		an.AnimationPlayed:Connect(function(tr)
			if Rec.state == "idle" or GENV.__MoveLogger ~= Self then return end
			local c = me()
			if not c then return end
			local h = hostOf(an)
			X.animHost = h and h.Name or "viewmodel"
			local ok, e = pcall(onAnim, c, tr)
			X.animHost = nil
			if not ok and C.Debug then warn("[ML] viewmodel anim: " .. tostring(e)) end
		end)
	end
	for _, d in cam:GetDescendants() do if d:IsA("Animator") then hookAn(d) end end
	cam.DescendantAdded:Connect(function(d) if d:IsA("Animator") then hookAn(d) end end)
	local shown = {}
	cam.ChildAdded:Connect(function(m)
		if Rec.state == "idle" or not m:IsA("Model") then return end
		shown[m] = now()
		log("STATE", me(), "viewmodel + '" .. m.Name .. "'", { kind = "viewmodel", name = m.Name, on = true })
	end)
	cam.ChildRemoved:Connect(function(m)
		local b = shown[m]
		shown[m] = nil
		if Rec.state == "idle" or not b then return end
		log("STATE", me(), "viewmodel - '" .. m.Name .. "' after " .. fn(now() - b, 3) .. "s", { kind = "viewmodel", name = m.Name, on = false })
	end)
end
-- (the RED section of a recording's summary: first-person vs third-person animations, shots, parries, packets)
function X.redOut(rec, a)
	local vm, tp, pk = {}, {}, {}
	for _, ev in pairs(rec.events) do
		local d = ev.data or {}
		if ev.cat == "ANIM" and ev.who == "YOU" then
			if d.viewmodel then vm[#vm + 1] = ev
			elseif string.sub(tostring(d.name or ""), 1, 3) == "3P_" then tp[#tp + 1] = ev end
		end
		if d.packet or d.sent then
			local k = (d.sent and "sent " or "") .. tostring(d.label)
			pk[k] = (pk[k] or 0) + 1
		end
	end
	a("RED (first-person): " .. (type(X.redPackets) == "number" and (X.redPackets .. " packets listened to") or tostring(X.redPackets or "packets not loaded")) ..
		(X.redOwn and (" · your own: " .. tostring(X.redOwn)) or ""))
	if #vm > 0 then
		a("  your viewmodel (first-person, in the camera - not your character's rig):")
		for _, ev in ipairs(vm) do
			a(string.format("    %+8.3f  %s  rbxassetid://%s  (%s, speed %s, on %s)", ev.rt or 0, tostring(ev.data.name), tostring(ev.data.id), tostring(ev.data.priority), fn(ev.data.speed or 1, 2), tostring(ev.data.viewmodel)))
		end
	end
	if #tp > 0 then
		a("  your third-person body (what others see - 3P_ animations):")
		for _, ev in ipairs(tp) do
			a(string.format("    %+8.3f  %s  rbxassetid://%s  (%s)", ev.rt or 0, tostring(ev.data.name), tostring(ev.data.id), tostring(ev.data.priority)))
		end
	end
	local ks = {}
	for k in pairs(pk) do ks[#ks + 1] = k end
	table.sort(ks)
	if #ks > 0 then
		local o = {}
		for _, k in ipairs(ks) do o[#o + 1] = k .. "×" .. pk[k] end
		a("  packets: " .. table.concat(o, "  "))
	end
end

function X.heroCall(l, n, re)
	if Rec.state == "idle" then return end
	for k = 1, n do
		local v = l[k]
		local tbl = type(v) == "table" and v.TBL
		if type(v) == "string" and k == 1 and v == "tproot" then tbl = "tproot" end
		if type(tbl) == "string" then
			local args = type(v) == "table" and v or { table.unpack(l, 1, n) }
			local d = { kind = "herocall", tbl = tbl, remote = sp(re, 3), full = X.full(args) }
			if tbl == "ExtraMapCloneInSlow" and typeof(args.map) == "Instance" then
				X.addMap(args.map, "Hero ExtraMapCloneInSlow", "ReplicatedStorage.Effects.Parts." .. tostring(args.mapname or "ExtraMapCloneInSlow"))
			elseif tbl == "QTEEvent" or tbl == "RuptureQTE" then
				d.qte = { lastsFor = args.lastsfor or args.Duration or 5 }
			elseif tbl == "tproot" then
				d.tp = l[2]
			elseif tbl == "BVPEAK" then
				-- (3.18) a push: its power, how long it's held, how it slows
				d.push = { power = tonumber(args.power), hold = tonumber(args.delaytime), slow = tonumber(args.delayforslowdown),
					life = tonumber(args.lifetimescale), style = typeof(args.tweenstyle) == "EnumItem" and args.tweenstyle.Name or tostring(args.tweenstyle),
					dir = typeof(args.tweendirection) == "EnumItem" and args.tweendirection.Name or tostring(args.tweendirection) }
			elseif type(args.Path) == "string" and (args.StartAt or args.Target) then
				-- (a cutscene camera: camera = (StartAt or Target.CFrame) * (CamOffset or CFrame.new(0, -3, 0)) * keyframe [* C1], FPS frames a second)
				local keys = X.camKeys(args.Path)
				d.cam = { path = args.Path, startAt = typeof(args.StartAt) == "CFrame" and args.StartAt or nil,
					target = typeof(args.Target) == "Instance" and args.Target:GetFullName() or nil,
					targetCF = typeof(args.Target) == "Instance" and args.Target:IsA("BasePart") and args.Target.CFrame or nil,
					camOffset = typeof(args.CamOffset) == "CFrame" and args.CamOffset or nil, c1 = typeof(args.C1) == "CFrame" and args.C1 or nil,
					fps = args.FPS or 60, pause = args.PauseDur, keys = keys }
			end
			local parts = REP:FindFirstChild("Effects")
			parts = parts and parts:FindFirstChild("Parts")
			local af = parts and parts:FindFirstChild(tbl)
			if af then X.noteAssets(af) d.assets = af:GetFullName() end
			log("WORLD", nil, "◈ Hero " .. tbl .. " " .. string.sub(d.full, 1, 200), d)
		end
	end
end

-- (3.6) the extra fields on an Effects line
function X.effExtra(d)
	local o = {}
	if d.world then o[#o + 1] = "World = " .. X.full(d.world) end
	if d.source then o[#o + 1] = "Source = " .. qs(d.source) .. ", SourceMatch = " .. fn(d.sourceScore or 0, 2) end
	if d.sourceAlt then
		local x = {}
		for _, s2 in pairs(d.sourceAlt) do x[#x + 1] = qs(s2) end
		o[#o + 1] = "SourceAlso = { " .. table.concat(x, ", ") .. " }"
	end
	if d.copyOf then o[#o + 1] = "CopyOf = " .. qs(d.copyOf) end
	if d.pooled then o[#o + 1] = "Pooled = true" end
	if d.inMap then o[#o + 1] = "InMap = " .. qs(d.inMap) end
	if d.anims and #d.anims > 0 then
		local x = {}
		for _, id in pairs(d.anims) do x[#x + 1] = qs("rbxassetid://" .. id) end
		o[#o + 1] = "Animations = { " .. table.concat(x, ", ") .. " }"
	end
	return #o > 0 and (", " .. table.concat(o, ", ")) or ""
end

-- (3.6) the world sections of a move table
function X.worldOut(rec, a, tm)
	local function each(kind, f)
		for _, e in pairs(rec.events) do
			if e.cat == "WORLD" and e.data.kind == kind then
				local ok, line = pcall(f, e, e.data)
				if ok and line then a("\t\t" .. line .. ",") end
			end
		end
	end
	a("\tTeleports = { -- your root jumped (From / To: world CFrames)")
	each("teleport", function(e, d)
		return string.format("{ At = %s, Distance = %s, From = %s, To = %s }", tm(e.rt), fn(d.distance, 2), X.full(d.from), X.full(d.to))
	end)
	a("\t},")
	a("\tMaps = { -- a map the game brought in: World = its pivot then; Min / Max: where its parts ended up (world); Source: what it was filled from")
	each("map", function(e, d)
		return string.format("{ At = %s, Name = %s, Path = %s, Why = %s, World = %s%s%s%s }", tm(e.rt), qs(d.name), qs(d.path), qs(d.why), d.world and X.full(d.world) or "nil",
			d.parts and (", Parts = " .. d.parts) or "", d.min and (", Min = " .. X.full(d.min) .. ", Max = " .. X.full(d.max)) or "", d.source and (", Source = " .. qs(d.source)) or "")
	end)
	a("\t},")
	a("\tEffectAnimations = { -- animations played on effect rigs (wings, hands, buildings): EffectAt = when that effect appeared; World / Offset = where the rig was")
	each("fxanim", function(e, d)
		return string.format("{ At = %s, Effect = %s, EffectAt = %s, Id = \"rbxassetid://%s\", Speed = %s, Length = %s, Looped = %s, Played = %s%s%s%s }", tm(e.rt), qs(d.effect),
			tm(d.effectAt or 0), tostring(d.id), fn(d.speed, 3), fn(d.length, 3), tostring(d.looped), fn(d.played or 0, 3),
			d.offsetCF and (", Offset = " .. X.full(d.offsetCF)) or "", d.world and (", World = " .. X.full(d.world)) or "", d.source and (", Source = " .. qs(d.source)) or "")
	end)
	a("\t},")
	a("\tCharacterCopies = { -- copies of a character (a body left behind, an after-image) - their parts in Effects say CopyOf")
	each("copy", function(e, d)
		return string.format("{ At = %s, Of = %s, Path = %s%s%s }", tm(e.rt), qs(d.of), qs(d.path), d.offsetCF and (", Offset = " .. X.full(d.offsetCF)) or "", d.world and (", World = " .. X.full(d.world)) or "")
	end)
	a("\t},")
	a("\tHeroCalls = { -- Hero's own calls to this screen (Remotes.RemoteEvent {TBL = ...} / \"tproot\"), every value in full")
	each("herocall", function(e, d)
		return string.format("{ At = %s, TBL = %s, Remote = %s%s, Args = %s }", tm(e.rt), qs(d.tbl), qs(d.remote), d.assets and (", Assets = " .. qs(d.assets)) or "", d.full)
	end)
	a("\t},")
	a("\tPushes = { -- (3.18) HB's BVPEAK pushes: Power (studs/s), Hold (s at full power), SlowDown / LifeScale (its slow-down), and Speed: what you actually moved at, every 0.05s from it")
	each("herocall", function(e, d)
		local p = d.push
		if not p then return nil end
		local sp2, nx = {}, e.rt
		for _, q in pairs(rec.path or {}) do
			if q.t >= nx and q.t <= e.rt + 1.2 and q.speed then
				sp2[#sp2 + 1] = "{ " .. fn(q.t - e.rt, 3) .. ", " .. fn(q.speed, 1) .. " }"
				nx = q.t + 0.05
			end
		end
		return string.format("{ At = %s, Power = %s, Hold = %s, SlowDown = %s, LifeScale = %s, Style = %q, Direction = %q, Speed = { %s } }", tm(e.rt),
			fn(p.power or 0, 2), fn(p.hold or 0, 3), fn(p.slow or 0, 3), fn(p.life or 0, 3), tostring(p.style), tostring(p.dir), table.concat(sp2, ", "))
	end)
	a("\t},")
	a("\tHeroCutscenes = { -- camera = (StartAt or TargetCFrame) * (CamOffset or CFrame.new(0, -3, 0)) * keyframe:Lerp(next, ...) [* C1]; keyframe numbers are frames at FPS (ReplicatedStorage.CustomCameraFolders[Path])")
	each("herocall", function(e, d)
		local c = d.cam
		if not c then return nil end
		local ks = {}
		for k, x in pairs(c.keys or {}) do
			if k > 3000 then break end
			local p, rx, ry, rz = x[2].Position, x[2]:ToOrientation()
			ks[#ks + 1] = string.format("{ %s, %s, %s, %s, %s, %s, %s }", fn(x[1], 2), fn(p.X, 3), fn(p.Y, 3), fn(p.Z, 3), fn(rx, 5), fn(ry, 5), fn(rz, 5))
		end
		return string.format("{ At = %s, Path = %s, StartAt = %s, Target = %s, TargetCFrame = %s, CamOffset = %s, C1 = %s, FPS = %s, PauseDur = %s, -- Keys: { frame, x, y, z, rx, ry, rz (radians, CFrame.fromOrientation) }\n\t\t\tKeys = { %s } }",
			tm(e.rt), qs(c.path), c.startAt and X.full(c.startAt) or "nil", c.target and qs(c.target) or "nil", c.targetCF and X.full(c.targetCF) or "nil",
			c.camOffset and X.full(c.camOffset) or "nil", c.c1 and X.full(c.c1) or "nil", fn(c.fps, 2), c.pause and fn(c.pause, 3) or "nil", table.concat(ks, ", "))
	end)
	a("\t},")
	a("\tQTE = { -- the QTE prompts (Hero's QTEEvent / RuptureQTE) and how they went (its QTEHit / QTEMiss sounds - not in Sounds)")
	each("herocall", function(e, d)
		if not d.qte then return nil end
		return string.format("{ At = %s, Kind = %s, LastsFor = %s }", tm(e.rt), qs(d.tbl), fn(tonumber(d.qte.lastsFor) or 0, 3))
	end)
	for _, e in pairs(rec.events) do
		if e.cat == "SOUND" and e.data.qte then
			a(string.format("\t\t{ At = %s, Kind = \"Result\", Sound = %s, Id = \"rbxassetid://%s\" },", tm(e.rt), qs(e.data.name), tostring(e.data.id)))
		end
	end
	a("\t},")
end

local function hb(dt)
	local w0 = os.clock()
	X.dt = (X.dt or dt) * 0.9 + dt * 0.1
	X.rootPush()
	pcall(X.tele)
	if Rec.state == "recording" then Rec.frames = (Rec.frames or 0) + 1 end
	if X.jobsLeft() > 0 then pcall(X.pump, C.JobMs / 1000) end
	pcall(X.laterStep)
	if Rec.state == "idle" then
		X.workMs = (X.workMs or 0) * 0.9 + (os.clock() - w0) * 100
		return
	end
	pcall(X.pollAnims)
	if Rec.state == "recording" then
		if dt > 0.05 and #(Rec.hitches or {}) < 60 then
			Rec.hitches = Rec.hitches or {}
			table.insert(Rec.hitches, { rd(now() - Rec.t0 - dt, 3), rd(dt, 3) })
		end
	end
	X.paths()
	if Rec.state == "recording" then
		pcall(X.wpnSample)
		local r0 = myRoot()
		if Rec.focus and r0 and r0.AssemblyLinearVelocity.Magnitude > 20 then X.fastAt = now() end
	end
	-- (young effects every frame: their tweens are usually 0.1-1.5s long)
	local tnow = now()
	if C.FxSampleHz <= 0 or tnow - (X.fxAt or 0) >= 1 / C.FxSampleHz then
		X.fxAt = tnow
		for _, e in pairs(logged) do
			if e.inst.Parent and tnow - e.born <= 3 then sampleFx(e, tnow) end
		end
	end
	local m0 = me()
	local velNow = C.Vel and (C.VelHz <= 0 or tnow - (X.velAt or 0) >= 1 / C.VelHz)
	if velNow then X.velAt = tnow end
	for m in pairs(velNow and tracked or {}) do
		-- (3.16: its root found once, and used for the range check too)
		local r = m.Parent and rootOf(m)
		if r and (m == m0 or Rec.victims[m] or (C.Others and inR(r.Position)) or isMe(m)) then
			if r then
				local v = r.AssemblyLinearVelocity
				local last = lastVel[m]
				lastVel[m] = v
				if last then
					local sp2 = v.Magnitude
					local prev = last.Magnitude
					local delta = (v - last).Magnitude
					local cross = (prev < C.Phase and sp2 >= C.Phase) or (prev >= C.Phase and sp2 < C.Phase)
					if delta > C.Spike or cross then
						local l = ldir(v)
						local k = cross and (sp2 >= C.Phase and "speedPhaseStart" or "speedPhaseEnd") or "impulse"
						log("VELOCITY", m, (k == "impulse" and "⚡ jump " or (k == "speedPhaseStart" and "▶ moving " or "◼ stopped ")) .. dw(l) .. " (|v| " .. fn(sp2, 1) .. ", Δ" .. fn(delta, 1) .. ")",
							{ kind = k, localVelocity = l, speed = rd(sp2, 2), delta = rd(delta, 2) })
					end
				end
			end
		end
	end
	acc = acc + dt
	if acc >= 0.1 then
		acc = 0
		g(tick)()
		g(X.sweepTracks)()
	end
	X.workMs = (X.workMs or 0) * 0.9 + (os.clock() - w0) * 100
end


-- (3.11) how your character is animated: its Animators (and what's playing on each), its Motor6Ds
function X.animSetup()
	local ok, str = pcall(function()
		local c = me()
		local list = {}
		for _, x in pairs(c and c:GetDescendants() or {}) do
			if x:IsA("Animator") then
				local n = #(sf(function() return x:GetPlayingAnimationTracks() end) or {})
				table.insert(list, x.Parent.ClassName .. " " .. x.Parent.Name .. " (" .. n .. " playing)")
			end
		end
		local motors = 0
		for _, x in pairs(c and c:GetDescendants() or {}) do if x:IsA("Motor6D") then motors += 1 end end
		local seen = 0
		for _ in pairs(X.seenList or {}) do seen += 1 end
		return "Animators: " .. (#list > 0 and table.concat(list, ", ") or "none") .. "; Motor6Ds: " .. motors .. "; tracks seen: " .. seen .. "; Character: " .. (c and c:GetFullName() or "?")
	end)
	return ok and str or ("?" .. tostring(str))
end
---------------------------------------------------------------------------------------------------
-- (3.11) every animation playing on you and anyone in scope, straight from their Animators (any Animator in the
-- character), whatever the rest of the logger made of it - written out as AllTracks
X.seen = {}
function X.sweepTracks()
	if Rec.state ~= "recording" then return end
	local list = { me() }
	for m in pairs(Rec.victims) do table.insert(list, m) end
	for _, m in pairs(list) do
		if m and m.Parent then
			-- (3.16: the Animators trackChar already found - not every descendant 10 times a second)
			local info = tracked[m]
			local ans = info and info.animators
			if not ans then
				ans = {}
				for _, x in pairs(m:GetDescendants()) do if x:IsA("Animator") then ans[#ans + 1] = x end end
			end
			for _, an in pairs(ans) do
				if an.Parent then
					for _, tr in pairs(sf(function() return an:GetPlayingAnimationTracks() end) or {}) do
						local a = tr.Animation
						local id = a and aid(a.AnimationId) or "?"
						local key = tostring(m) .. "|" .. id
						local rec = X.seen[key]
						if not rec or (now() - rec.last) > 0.25 then
							-- (a new play: first time, or after a gap)
							rec = { who = isMe(m) and "YOU" or m.Name, id = id, first = now() - (Rec.t0 or now()), last = now(), prio = tr.Priority.Name,
								len = tr.Length, looped = tr.Looped, speed = tr.Speed, tp = tr.TimePosition, host = an.Parent and an.Parent.ClassName or "?" }
							X.seenList = X.seenList or {}
							table.insert(X.seenList, rec)
							X.seen[key] = rec
						end
						rec.last = now()
						if rec.who == "YOU" and not tr.Looped and tr.Priority.Value >= Enum.AnimationPriority.Action.Value then X.swingAt = now() end
					end
				end
			end
		end
	end
end

local function scanChars()
	for _, p in pairs(P:GetPlayers()) do if p.Character then trackChar(p.Character) end end
	local function scan(c, d)
		for _, k in pairs(c:GetChildren()) do
			if k:IsA("Model") and k:FindFirstChildOfClass("Humanoid") then
				trackChar(k)
			elseif d > 0 and (k:IsA("Folder") or k:IsA("Model")) then
				scan(k, d - 1)
			end
		end
	end
	scan(workspace, 2)
end
local function scanHB()
	if not myRoot() then return end
	local n = 0
	local function scan(c, d)
		for _, k in ipairs(c:GetChildren()) do
			n = n + 1
			if n % 300 == 0 then X.check() end
			if k:IsA("BasePart") and isHB(k.Name) and inR(k.Position) then
				hookHB(k, chOf(k))
			elseif d > 0 and (k:IsA("Folder") or k:IsA("Model")) then
				scan(k, d - 1)
			end
		end
	end
	scan(workspace, 4)
end
-- (3.16) characters, dummies and hitboxes already in the world: in the background (a few ms a frame) - they froze the
-- first frame of a recording; anything new is caught as it appears anyway
function X.scans()
	if not C.ScanSpread then
		scanChars() scanDummies() scanHB()
		return
	end
	if X.scanQueued then return end
	X.scanQueued = true
	scanChars() -- (cheap: two levels - who's here, before anything they do)
	X.job(function()
		X.scanQueued = false
		pcall(scanDummies)
		pcall(scanHB)
	end)
end
function setState(s)
	Rec.state = s
	HK.on = s ~= "idle" or (X.ui ~= nil and X.ui.on)
	if s == "armed" or s == "recording" then HK.n = 0 end
	if Hooks.onState then task.spawn(g(Hooks.onState)) end
end
local scanned = false
function arm()
	if Rec.state == "recording" then return end
	if X.finishing then
		-- (armed again as soon as the last one is written up)
		X.afterFinish = X.afterFinish or function() arm() end
		return
	end
	if not scanned then
		scanned = true
		-- (3.16: a few ms a frame - the whole map's descendants at once froze the first arm)
		X.job(function()
			for _, r in { workspace, SND, PG } do
				X.walk(r, function(d) if d.ClassName == "Sound" then hookSnd(d) end end)
			end
		end)
	end
	X.scans()
	pcall(X.srcIndex)
	pcall(X.scanParked)
	Rec.pre, Rec.preH = {}, 1
	setState("armed")
end
local function saveFolder(n)
	if not C.Clone then return nil end
	if not LoggedRoot or not LoggedRoot.Parent then
		LoggedRoot = REP:FindFirstChild("MoveLogger_Logged") or Instance.new("Folder")
		LoggedRoot.Name = "MoveLogger_Logged"
		LoggedRoot.Parent = REP
	end
	local f = Instance.new("Folder")
	f.Name = n
	f.Parent = LoggedRoot
	return f
end

-- (3.21) a recording started from the Record tab / F6 / F7 is a plain one: no Combat- or Auto-tab focus left over from
-- before (that made it stop like an auto one, skip the Moves tab and get the last auto move's name)
function X.plainRec()
	if X.autoOn and X.autoOn() then return end
	if X.focus then
		X.focus = nil
		X.queue = nil
		if UI.refreshCombat then pcall(UI.refreshCombat) end
	end
	if UI.nameBox and X.setName and UI.nameBox.Text == X.setName then UI.nameBox.Text = "" end
	X.setName = nil
end

function startRec(reason, phase)
	-- (3.24) a Combat-tab recording is one whole thing: whoever's next to you is tracked from the start (a dash's
	-- animation used to start it as a "startup" phase - no victims till F9: its hit, the dummy's hit sounds, lost)
	if phase == "startup" and X.focus and X.focus.kind ~= "auto" and not C.Adv then phase = nil end
	if Rec.state == "recording" then return end
	-- (3.16: the last one is still being written up - this starts right after)
	if X.finishing then
		X.afterFinish = function() startRec(reason, phase) end
		return
	end
	if Rec.state == "idle" then arm() end
	X.scans()
	Rec.count = Rec.count + 1
	Rec.t0 = now()
	X.seen, X.seenList = {}, {}
	Rec.events, Rec.victims, Rec.path, Rec.vpaths = {}, {}, {}, {}
	pcall(X.PR.start)
	Rec.st0, Rec.pings, Rec.lastPath, Rec.treeBudget = X.srv(), {}, nil, { n = 0 }
	Rec.frames, Rec.hitches = 0, {}
	Rec.reason = reason or "manual"
	-- (3.21: an Auto-tab focus only while the Auto tab is running)
	if X.focus and X.focus.kind == "auto" and not (X.autoOn and X.autoOn()) then X.focus = nil end
	Rec.focus = X.focus
	X.swingAt, X.fastAt = nil, nil
	Rec.adv = C.Adv or phase == "startup"
	Rec.phase = (Rec.adv and phase ~= "hit") and "startup" or "hit"
	Rec.noVic = Rec.adv and Rec.phase == "startup"
	Rec.hitAt = Rec.phase == "hit" and Rec.t0 or nil
	local r = myRoot()
	Rec.startCF = r and r.CFrame or nil
	Rec.startVel = r and ldir(r.AssemblyLinearVelocity) or Vector3.zero
	Rec.startSpd = r and rd(r.AssemblyLinearVelocity.Magnitude, 2) or 0
	Rec.peak = Rec.startSpd
	logged, clones, sigs = {}, 0, {}
	X.far = {}
	Rec.save = saveFolder("Rec" .. Rec.count)
	cam.fov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
	cam.run, cam.shake, cam.cut = nil, nil, nil
	cam.ctype = workspace.CurrentCamera and workspace.CurrentCamera.CameraType or nil
	snapPosts()
	local cut = Rec.t0 - ((phase == "hit" and reason == "hit") and math.max(C.Preroll, C.HitPreroll or 0) or C.Preroll)
	X.cnt = {}
	for k = Rec.preH or 1, #Rec.pre do
		local ev = Rec.pre[k]
		if ev and ev.t >= cut then
			Rec.events[#Rec.events + 1] = ev
			X.cnt[ev.cat] = (X.cnt[ev.cat] or 0) + 1
		end
	end
	Rec.pre, Rec.preH = {}, 1
	Rec.lastAct = now()
	setState("recording")
	snapAll()
	pcall(X.recStart)
	if Rec.phase == "startup" then log("MARKER", me(), "══ STARTUP PHASE ══ (no victims)", { kind = "startupPhase" }) end
	if C.UIWithMoves and X.uiStart and not X.ui.on then pcall(X.uiStart, "move") end
end

function hitPhase()
	if Rec.state ~= "recording" then startRec("hit", "hit") return end
	if not Rec.adv or Rec.phase ~= "startup" then toast("already in the hit phase") return end
	Rec.hitAt = now()
	Rec.phase = "hit"
	Rec.noVic = false
	Rec.lastAct = now()
	Rec.victims = {}
	log("MARKER", me(), "══ HIT PHASE ══", { kind = "hitPhase" })
	X.scans()
	snapAll()
	toast("hit phase recording")
	if Hooks.onState then task.spawn(g(Hooks.onState)) end
end

local function phases(path)
	local o, cur = {}, nil
	for _, p in pairs(path) do
		local s = p.speed or 0
		if s >= C.Phase then
			if not cur then cur = { from = p.t, peak = s, peakAt = p.t, dir = p.vel } end
			if s > cur.peak then cur.peak = s cur.peakAt = p.t cur.dir = p.vel end
			cur.to = p.t
		elseif cur then
			if cur.to - cur.from >= 0.1 then o[#o + 1] = cur end
			cur = nil
		end
	end
	if cur and (cur.to or cur.from) - cur.from >= 0.1 then o[#o + 1] = cur end
	return o
end

local function finish(reason)
	X.drainSoft()
	local evs = Rec.events
	table.sort(evs, function(a, b) return a.t < b.t end)
	local sd = (Rec.hitAt and Rec.hitAt > Rec.t0) and (Rec.hitAt - Rec.t0) or nil
	for _, ev in pairs(evs) do
		ev.rt = ev.t - Rec.t0
		if sd then ev.phase = ev.rt < sd and "startup" or "hit" end
		if ev.model and Rec.victims[ev.model] then ev.victim = true end
	end
	local dur = 0
	for _, ev in pairs(evs) do dur = math.max(dur, ev.rt) end
	for _, ph in pairs(phases(Rec.path)) do
		local ev = log("VELOCITY", me(), "▶ motion " .. fn(ph.to - ph.from, 2) .. "s, peak " .. fn(ph.peak, 1) .. " studs/s " .. dw(ph.dir),
			{ kind = "velocityPhase", localVelocity = ph.dir, peakSpeed = rd(ph.peak, 2), duration = rd(ph.to - ph.from, 3) })
		if ev then
			ev.rt = ph.from
			if sd then ev.phase = ev.rt < sd and "startup" or "hit" end
			evs[#evs + 1] = ev
		end
	end
	table.sort(evs, function(a, b) return a.rt < b.rt end)
	-- (3.13: attacks of yours seen playing (AllTracks) that weren't caught as they started: filled in)
	if pcall(X.fillAnims, evs) then table.sort(evs, function(a, b) return a.rt < b.rt end) end
	local nb = X.finName or (UI.nameBox and UI.nameBox.Text) or ""
	X.finName = nil
	local name = nb ~= "" and nb or nil
	if not name then
		for _, ev in pairs(evs) do
			-- (3.7: not the game's plumbing - sounds, shakes, preloads)
			if ev.cat == "REMOTE" and ev.data.label and (ev.model == me() or ev.model == nil) and not any(ev.data.label, { "sound", "shake", "preload", "prep", "bvpeak", "tween", "emit", "trainer", "cutscene", "tproot" }) then name = ev.data.label break end
		end
	end
	if not name then
		for _, ev in pairs(evs) do
			if ev.cat == "ANIM" and ev.who == "YOU" and ev.data.id and not ev.data.kind then
				name = ev.data.name ~= "Animation" and ev.data.name or ("anim " .. ev.data.id)
				break
			end
		end
	end
	name = name or ("Recording " .. Rec.count)
	local vics, vinfo = {}, {}
	for m, v in pairs(Rec.victims) do
		if not isMe(m) and not vinfo[v.name] then
			vics[#vics + 1] = v.name
			local why = {}
			for k, x in pairs(v) do if type(k) == "string" and x == true then why[#why + 1] = k end end
			vinfo[v.name] = { reasons = why, minDist = v.minDist, peak = v.peak, hp = v.hp, maxhp = v.maxhp, firstAt = rd(v.firstAt - Rec.t0, 3), track = Rec.vpaths[m] }
		end
	end
	local net = nil
	if #Rec.pings > 0 then
		local sum, mn, mx = 0, math.huge, 0
		for _, x in pairs(Rec.pings) do sum = sum + x mn = math.min(mn, x) mx = math.max(mx, x) end
		local avg = sum / #Rec.pings
		local dev = 0
		for _, x in pairs(Rec.pings) do dev = dev + (x - avg) ^ 2 end
		net = { ping = rd(avg * 1000, 1), min = rd(mn * 1000, 1), max = rd(mx * 1000, 1), jitter = rd(math.sqrt(dev / #Rec.pings) * 1000, 1), fps = rd(1 / math.max(1e-3, X.dt or 1 / 60), 0) }
		net.avgFps = rd((Rec.frames or 0) / math.max(0.05, dur or 1), 0)
		net.hitches = Rec.hitches
	end
	local rec = { index = Rec.count, name = name, duration = dur, events = evs, victims = vics, vinfo = vinfo, reason = reason, net = net, allTracks = X.seenList, animSetup = X.animSetup(),
		startReason = Rec.reason, path = Rec.path, startVel = Rec.startVel, startSpd = Rec.startSpd, peak = Rec.peak,
		startup = sd, advanced = Rec.adv and sd ~= nil, save = Rec.save and Rec.save:GetFullName() or nil,
		character = me() and me().Name or "?", placeId = game.PlaceId, when = os.date("%Y-%m-%d %H:%M:%S") }
	pcall(X.recFinish, rec)
	pcall(function() rec.precise = X.PR.take() end)
	rec.t0 = Rec.t0
	rec.focus = Rec.focus
	if Rec.focus then rec.label = Rec.focus.label end
	Rec.focus = nil
	if Rec.save then Rec.save.Name = "Rec" .. Rec.count .. " " .. string.gsub(name, "[^%w _%-]", "") end
	local cnt = {}
	for _, ev in pairs(evs) do cnt[ev.cat] = (cnt[ev.cat] or 0) + 1 end
	rec.cnt = cnt
	Hist[#Hist + 1] = rec
	while #Hist > 40 do table.remove(Hist, 1) end
	Sel = #Hist
	Rec.adv, Rec.noVic, Rec.hitAt = false, false, nil
	if Hooks.onFinish then task.spawn(g(Hooks.onFinish), rec) end
end

function stopRec(reason)
	if Rec.state ~= "recording" then
		if not X.finishing then setState("idle") end
		return
	end
	X.cutEnd(workspace.CurrentCamera)
	flush()
	-- (3.16: written up over a few frames - its leftover work, then the block - instead of freezing the game at the end)
	if X.ui and X.ui.on and X.ui.auto then pcall(X.uiStop, UI.nameBox and UI.nameBox.Text ~= "" and UI.nameBox.Text or nil) end
	X.finishing = true
	-- (the name typed for it now - the Combat tab may put the next one's name in the box while this is written up)
	X.finName = UI.nameBox and UI.nameBox.Text or ""
	setState("idle")
	if toast then pcall(toast, "saving…") end
	task.spawn(function()
		local ok, err = pcall(finish, reason or "manual")
		if not ok then warn("[ML] finish: " .. tostring(err)) end
		X.finishing = false
		local after = X.afterFinish
		X.afterFinish = nil
		if after then
			after()
		elseif Rec.state == "idle" and C.AutoArm and reason ~= "manual" then
			arm()
		end
	end)
end

---------------------------------------------------------------------------------------------------
-- (3.12) M1s / combos, your inputs, weapons, and every change made to an effect after it appeared
---------------------------------------------------------------------------------------------------
X.BODY = {}
for _, n in pairs({ "Head", "Torso", "HumanoidRootPart", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "UpperTorso", "LowerTorso",
	"LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot" }) do X.BODY[n] = true end
X.ARMS = { ["Right Arm"] = "Right", ["Left Arm"] = "Left", RightHand = "Right", LeftHand = "Left", RightLowerArm = "Right", LeftLowerArm = "Left",
	RightUpperArm = "Right", LeftUpperArm = "Left" }
X.WPNWORDS = { "sword", "katana", "blade", "axe", "weapon", "handle", "gun", "bat", "staff", "spear", "scythe", "hammer", "knife", "dagger",
	"glove", "gauntlet", "sheath", "saber", "sabre", "club", "mace", "lance", "rapier", "cleaver", "pipe", "crowbar", "shield", "bow", "claw", "hilt", "scabbard" }
X.ACT = { Action = true, Action2 = true, Action3 = true, Action4 = true }
X.chgN = 0

-- the state you were in as an animation of yours started (in the air, holding jump, moving which way, last input)
function X.animState(d)
	local c = me()
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h then return end
	d.air = h.FloorMaterial == Enum.Material.Air
	d.hstate = h:GetState().Name
	d.jump = h.Jump or UIS:IsKeyDown(Enum.KeyCode.Space)
	local r = rootOf(c)
	if r and h.MoveDirection.Magnitude > 0.1 then d.moveDir = r.CFrame:VectorToObjectSpace(h.MoveDirection) end
	if X.lastIn and now() - X.lastIn.t < 0.6 then d.input = { key = X.lastIn.key, ago = rd(now() - X.lastIn.t, 3), button = X.lastIn.button } end
end

---------------------------------------------------------------------------------------------------
-- your inputs: keys, clicks, taps (and which on-screen button a tap was on - mobile M1 / dash buttons)
function X.guiAt(pos)
	local GS = game:GetService("GuiService")
	local inset = sf(function() return GS:GetGuiInset() end) or Vector2.zero
	for _, p in pairs({ Vector2.new(pos.X, pos.Y), Vector2.new(pos.X, pos.Y) + inset }) do
		local list = sf(function() return PG:GetGuiObjectsAtPosition(p.X, p.Y) end)
		if list then
			for _, o in pairs(list) do
				if o.Visible and mine(o) then return nil, true end
			end
			for _, o in pairs(list) do
				if o:IsA("GuiButton") and o.Visible and not mine(o) then return sp(o, 3) end
			end
		end
	end
	return nil
end
function X.onInput(inp, proc, began)
	if Rec.state == "idle" or not C.Inputs then return end
	local ut = inp.UserInputType
	local key
	if ut == Enum.UserInputType.Keyboard then key = inp.KeyCode.Name
	elseif ut == Enum.UserInputType.MouseButton1 then key = "M1"
	elseif ut == Enum.UserInputType.MouseButton2 then key = "M2"
	elseif ut == Enum.UserInputType.Touch then key = "Touch"
	elseif string.find(ut.Name, "Gamepad", 1, true) then key = inp.KeyCode.Name
	end
	if not key or key == "F6" or key == "F7" or key == "F8" or key == "F9" or key == "Unknown" then return end
	local button = nil
	if began and (key == "Touch" or key == "M1") then
		local onMine
		button, onMine = X.guiAt(inp.Position)
		if onMine then return end
	end
	-- (a finger dragging the camera: no button under it - not an input worth logging)
	if key == "Touch" and not button then return end
	if not began and key == "Touch" then return end
	local c = me()
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local d = { kind = began and "down" or "up", key = key, proc = proc, button = button, air = h and h.FloorMaterial == Enum.Material.Air or false }
	if began then
		X.inAt = now()
		-- (3.13: a Combat-tab mode is armed: your first input starts it)
		if Rec.state == "armed" and X.focus then startRec("input " .. key) end
		X.lastIn = { key = key, t = now(), button = button }
		X.downAt = X.downAt or {}
		X.downAt[key] = now()
	elseif X.downAt and X.downAt[key] then
		d.held = rd(now() - X.downAt[key], 3)
	end
	log("INPUT", c, (began and "⌨ " or "⌨ release ") .. key .. (button and (" on '" .. button .. "'") or "") .. (d.held and (" (held " .. fn(d.held, 2) .. "s)") or "") ..
		(d.air and began and " (in the air)" or ""), d)
end
X.btnDone = setmetatable({}, { __mode = "k" })
function X.hookBtn(b)
	if X.btnDone[b] or not b:IsA("GuiButton") or mine(b) then return end
	X.btnDone[b] = true
	cn(b.Activated:Connect(g(function()
		if X.ui and X.ui.on then pcall(X.uiLog, "press", b, "button pressed", nil) end
		if Rec.state == "idle" or not C.Inputs then return end
		local nm = sp(b, 3)
		X.inAt = now()
		if Rec.state == "armed" and X.focus then startRec("button " .. nm) end
		X.lastIn = { key = "Button", t = now(), button = nm }
		log("INPUT", me(), "⌨ button '" .. nm .. "'", { kind = "button", key = "Button", button = nm })
	end)))
end
function X.wireInputs()
	cn(UIS.InputBegan:Connect(g(function(i, p) X.onInput(i, p, true) end)))
	cn(UIS.InputEnded:Connect(g(function(i, p) X.onInput(i, p, false) end)))
	task.spawn(g(function()
		for _, d in pairs(PG:GetDescendants()) do X.hookBtn(d) end
	end))
	cn(PG.DescendantAdded:Connect(g(function(d) if d:IsA("GuiButton") then X.hookBtn(d) end end)))
end

---------------------------------------------------------------------------------------------------
-- every change made to something after it appeared: each property set on it or anything in it (tweens step by step,
-- emitters switched on / off, sizes, colours, CFrames - from where you started), attributes, things added / removed
X.CHGSKIP = { Parent = true, Name = true, Archivable = true, AssemblyLinearVelocity = true, AssemblyAngularVelocity = true,
	AssemblyCenterOfMass = true, AssemblyMass = true, AssemblyRootPart = true, ReceiveAge = true, ResizeIncrement = true, ResizeableFaces = true,
	Position = true, Orientation = true, Rotation = true, WorldPosition = true, WorldOrientation = true, WorldCFrame = true, WorldAxis = true,
	WorldSecondaryAxis = true, Axis = true, SecondaryAxis = true, ExtentsCFrame = true, ExtentsSize = true, LocalTransparencyModifier = true,
	TimePosition = true, PlaybackLoudness = true, IsPlaying = true, IsLoaded = true, TimeLength = true, CurrentPhysicalProperties = true, Mass = true,
	BrickColor = true, AbsolutePosition = true, AbsoluteSize = true, AbsoluteRotation = true, Transform = true, CurrentAngle = true }
function X.watchChanges(root, d, born, life)
	if not C.Changes or not root or not root.Parent then return end
	if d.changesOn then return end
	d.changesOn = true
	local L = d.changes or {}
	d.changes = L
	local cs, lastT, pend, n = {}, {}, {}, 0
	local stopped = false
	local function rel(i)
		if i == root then return "." end
		if not i:IsDescendantOf(root) then return "<outside> " .. sp(i, 3) end
		local o, x = {}, i
		while x and x ~= root do table.insert(o, 1, x.Name) x = x.Parent end
		return table.concat(o, ".")
	end
	local function val(i, k)
		local v = gp(i, k)
		local t = typeof(v)
		if t == "Instance" then return { ref = rel(v) } end
		if t == "CFrame" and k == "CFrame" and i:IsA("BasePart") and Rec.startCF then return Rec.startCF:ToObjectSpace(v) end
		if t == "function" or t == "table" or t == "thread" or t == "RBXScriptSignal" then return nil end
		return v
	end
	local function put1(i, k, v)
		if stopped or X.chgN >= C.MaxChanges or #L >= 2500 then return end
		X.chgN = X.chgN + 1
		L[#L + 1] = { rd(now() - born, 3), rel(i), k, v }
	end
	local function one(i, k)
		if stopped or X.CHGSKIP[k] then return end
		-- (the camera itself moves every frame - that's in Camera already)
		if i:IsA("Camera") and (k == "CFrame" or k == "Focus" or k == "ViewportSize" or k == "NearPlaneZ") then return end
		local ik = lastT[i]
		if not ik then ik = {} lastT[i] = ik end
		local t = now()
		-- (a tween sets its property every frame: kept 30 times a second, and its last value always)
		local step = 1 / math.max(C.ChangeHz, 1)
		if ik[k] and t - ik[k] < step then
			pend[i] = pend[i] or {}
			if not pend[i][k] then
				pend[i][k] = true
				-- (3.16: one list checked every frame - not a new thread for each)
				X.later(step, function()
					if pend[i] then pend[i][k] = nil end
					ik[k] = now()
					local v = val(i, k)
					if v ~= nil then put1(i, k, v) end
				end)
			end
			return
		end
		ik[k] = t
		local v = val(i, k)
		if v ~= nil then put1(i, k, v) end
	end
	local function watch(i)
		if n >= C.WatchMax or i:IsA("LuaSourceContainer") then return end
		n = n + 1
		if i:IsA("ValueBase") then
			cs[#cs + 1] = i.Changed:Connect(g(function(v)
				if typeof(v) == "Instance" then v = { ref = rel(v) } end
				put1(i, "Value", v)
			end))
		else
			cs[#cs + 1] = i.Changed:Connect(g(function(k) if type(k) == "string" then one(i, k) end end))
		end
		cs[#cs + 1] = i.AttributeChanged:Connect(g(function(k) put1(i, "@" .. k, i:GetAttribute(k)) end))
	end
	watch(root)
	for _, x in pairs(root:GetDescendants()) do watch(x) end
	cs[#cs + 1] = root.DescendantAdded:Connect(g(function(x)
		if stopped then return end
		local tree = sf(X.snap, x, { n = C.TreeNodes - 50 })
		put1(x, "+", { added = x.ClassName, tree = tree })
		watch(x)
	end))
	cs[#cs + 1] = root.DescendantRemoving:Connect(g(function(x) put1(x, "-", { removed = x.ClassName }) end))
	local function stop()
		if stopped then return end
		stopped = true
		for _, c in pairs(cs) do c:Disconnect() end
	end
	cs[#cs + 1] = root.AncestryChanged:Connect(g(function(_, p) if p == nil then stop() end end))
	task.delay(life or C.ChangeLife, stop)
	X.chgStops = X.chgStops or {}
	X.chgStops[#X.chgStops + 1] = stop
end
-- (3.16) things to do a moment later, checked each frame (oldest first) - instead of a task.delay each
X.lq, X.lqh = {}, 1
function X.later(dt, f)
	X.lq[#X.lq + 1] = { os.clock() + dt, f }
end
function X.laterStep()
	local q, h = X.lq, X.lqh
	local t = os.clock()
	local n = #q
	-- (they're all the same short delay, so the list is in time order)
	while h <= n and q[h][1] <= t do
		local f = q[h][2]
		q[h] = false
		h = h + 1
		local ok, e = pcall(f)
		if not ok and C.Debug then warn("[ML] later: " .. tostring(e)) end
	end
	if h > n then
		if n > 0 then table.clear(q) end
		h = 1
	elseif h > 512 then
		X.lq = table.move(q, h, n, 1, {})
		h = 1
	end
	X.lqh = h
end
-- one change, as Luau
function X.chgLua(c)
	local v = c[4]
	local vs
	if type(v) == "table" and v.added then
		vs = string.format("%q", v.added) .. (v.tree and (", " .. string.gsub(string.gsub(X.treeLua(v.tree, ""), "\n%s*", " "), "%s+", " ")) or "")
	elseif type(v) == "table" and v.removed then
		vs = string.format("%q", v.removed)
	else
		vs = X.lit(v) or qs(tostring(v))
	end
	return string.format("{ %s, %q, %q, %s }", fn(c[1], 3), c[2], c[3], vs)
end

---------------------------------------------------------------------------------------------------
-- weapons: whatever your character holds or wears that isn't its body - tools, swords / axes / gloves welded or
-- jointed to an arm, a sheath on the back - how it's attached (the joint, C0 / C1), where it sits, what it's made of
-- (a builder), how it moves as you swing (from your root, 30 times a second), and anything switched on in it
function X.jointOf(c, parts)
	local set = {}
	for _, p in pairs(parts) do set[p] = true end
	for _, j in pairs(c:GetDescendants()) do
		if j:IsA("JointInstance") or j:IsA("WeldConstraint") or j:IsA("RigidConstraint") then
			local p0, p1 = gp(j, "Part0"), gp(j, "Part1")
			if j:IsA("RigidConstraint") then
				local a0, a1 = gp(j, "Attachment0"), gp(j, "Attachment1")
				p0, p1 = a0 and a0.Parent, a1 and a1.Parent
			end
			if p0 and p1 then
				if set[p1] and X.BODY[p0.Name] and p0:IsDescendantOf(c) then return j, p0, p1 end
				if set[p0] and X.BODY[p1.Name] and p1:IsDescendantOf(c) then return j, p1, p0 end
			end
		end
	end
	return nil
end
function X.wpnScan(c)
	local out = {}
	if not c then return out end
	local function word(n) return any(n, X.WPNWORDS) end
	for _, ch in pairs(c:GetChildren()) do
		local skip = X.BODY[ch.Name] or ch:IsA("Humanoid") or ch:IsA("LuaSourceContainer") or ch:IsA("ValueBase") or ch:IsA("Clothing")
			or ch:IsA("BodyColors") or ch:IsA("CharacterMesh") or ch:IsA("ShirtGraphic") or mine(ch)
		local parts = {}
		if not skip then
			if ch:IsA("BasePart") then parts[1] = ch end
			for _, x in pairs(ch:GetDescendants()) do if x:IsA("BasePart") then parts[#parts + 1] = x end end
		end
		if #parts > 0 then
			local j, limb, held = X.jointOf(c, parts)
			local named = word(ch.Name)
			if not named then
				for _, x in pairs(ch:GetDescendants()) do if (x:IsA("BasePart") or x:IsA("DataModelMesh")) and word(x.Name) then named = true break end end
			end
			local ext = sf(function() return ch:IsA("BasePart") and ch.Size or (ch:IsA("Model") and ch:GetExtentsSize()) or nil end)
			if not ext and held then ext = held.Size end
			local big = ext and math.max(ext.X, ext.Y, ext.Z) >= 2.5
			local acc = ch:IsA("Accessory") and sf(function() return ch.AccessoryType.Name end) or nil
			local hatlike = acc and any(acc, { "hat", "hair", "face", "neck", "eyebrow", "eyelash" })
			local isW = ch:IsA("Tool") or named or (limb and X.ARMS[limb.Name] ~= nil and not hatlike)
				or (limb and big and not hatlike and not ch:IsA("Accessory")) or (j and j:IsA("Motor6D") and not hatlike)
			if isW then
				local main = (ch:IsA("Tool") and ch:FindFirstChild("Handle")) or held or parts[1]
				local w = { root = ch, name = ch.Name, class = ch.ClassName, path = sp(ch, 3), main = main, mainName = main.Name, joint = j, limb = limb,
					hand = limb and X.ARMS[limb.Name] or nil, size = ext, accType = acc, parts = #parts }
				if limb then w.fromLimb = limb.CFrame:ToObjectSpace(main.CFrame) end
				local r = rootOf(c)
				if r then w.fromRoot = r.CFrame:ToObjectSpace(main.CFrame) end
				if j then
					w.jinfo = { class = j.ClassName, name = j.Name, parent = sp(j.Parent, 2), part0 = gp(j, "Part0") and gp(j, "Part0").Name or "?",
						part1 = gp(j, "Part1") and gp(j, "Part1").Name or "?", c0 = gp(j, "C0"), c1 = gp(j, "C1") }
				end
				w.meshes = {}
				for _, x in pairs(ch:GetDescendants()) do
					if (x:IsA("MeshPart") or x:IsA("SpecialMesh") or x:IsA("SurfaceAppearance") or x:IsA("Decal") or x:IsA("Texture")) and #w.meshes < 12 then
						w.meshes[#w.meshes + 1] = dumpMesh(x)
					end
				end
				if ch:IsA("MeshPart") then table.insert(w.meshes, 1, dumpMesh(ch)) end
				w.fx = {}
				for _, x in pairs(ch:GetDescendants()) do
					if (x:IsA("ParticleEmitter") or x:IsA("Trail") or x:IsA("Beam") or x:IsA("Light")) and #w.fx < 40 then
						w.fx[#w.fx + 1] = x.ClassName .. " '" .. x.Name .. "' " .. (gp(x, "Enabled") and "on" or "off")
					end
				end
				out[#out + 1] = w
			end
		end
	end
	return out
end
function X.wpnText(w)
	return "🗡 " .. w.class .. " '" .. w.name .. "'" .. (w.hand and (" in your " .. string.lower(w.hand) .. " hand") or (w.limb and (" on " .. w.limb.Name) or "")) ..
		(w.jinfo and (" (" .. w.jinfo.class .. " " .. w.jinfo.part0 .. "→" .. w.jinfo.part1 .. ")") or "") .. (w.size and (" size " .. v3s(w.size)) or "")
end
-- at the start of a recording: what you hold, and watch it
function X.wpnStart()
	X.W = { list = {}, motion = {}, lastS = 0 }
	if not C.Weapons then return end
	local c = me()
	if not c then return end
	for _, w in pairs(X.wpnScan(c)) do X.wpnAdd(w, "held") end
	X.W.conns = {}
	local pendScan = false
	local function rescan()
		if pendScan then return end
		pendScan = true
		task.delay(0.1, g(function()
			pendScan = false
			if Rec.state ~= "recording" or not X.W then return end
			local now2 = X.wpnScan(c)
			local seen = {}
			for _, w in pairs(now2) do
				seen[w.root] = true
				local old = nil
				for _, o in pairs(X.W.list) do if o.root == w.root then old = o break end end
				if not old then
					X.wpnAdd(w, "drawn")
				elseif (old.limb ~= w.limb) or (old.jinfo and w.jinfo and (old.jinfo.c0 ~= w.jinfo.c0 or old.jinfo.part0 ~= w.jinfo.part0)) then
					local ev = log("WEAPON", c, "🗡 '" .. w.name .. "' moved: " .. (w.limb and w.limb.Name or "?") .. (w.jinfo and (" C0 " .. cfl(w.jinfo.c0)) or ""),
						{ kind = "moved", name = w.name, limb = w.limb and w.limb.Name, c0 = w.jinfo and w.jinfo.c0, c1 = w.jinfo and w.jinfo.c1, fromLimb = w.fromLimb })
					old.limb, old.jinfo, old.hand, old.main = w.limb, w.jinfo, w.hand, w.main
					if ev then old.moves = old.moves or {} table.insert(old.moves, ev) end
				end
			end
			for _, o in pairs(X.W.list) do
				if not seen[o.root] and not o.gone then
					o.gone = now()
					log("WEAPON", c, "🗡 '" .. o.name .. "' put away / removed", { kind = "removed", name = o.name })
				end
			end
		end))
	end
	table.insert(X.W.conns, c.DescendantAdded:Connect(g(function(x)
		if x:IsA("BasePart") or x:IsA("Tool") or x:IsA("Accessory") or x:IsA("Model") or x:IsA("JointInstance") or x:IsA("WeldConstraint") then rescan() end
	end)))
	table.insert(X.W.conns, c.DescendantRemoving:Connect(g(function(x)
		if x:IsA("BasePart") or x:IsA("Tool") or x:IsA("Accessory") or x:IsA("Model") or x:IsA("JointInstance") or x:IsA("WeldConstraint") then rescan() end
	end)))
end
function X.wpnAdd(w, why)
	w.d = { name = w.name }
	w.since = now()
	w.ev = log("WEAPON", me(), X.wpnText(w) .. (why == "drawn" and "  (drawn)" or ""), { kind = why, name = w.name, class = w.class })
	w.d.tree = sf(X.snap, w.root, { n = C.TreeNodes - 300 })
	pcall(X.watchChanges, w.root, w.d, Rec.t0 or now(), C.MaxLen + 5)
	if w.joint then
		w.jd = {}
		pcall(X.watchChanges, w.joint, w.jd, Rec.t0 or now(), C.MaxLen + 5)
	end
	w.samples = {}
	X.W.list[#X.W.list + 1] = w
end
-- (every frame while recording: each weapon's main part from your root, 30 times a second)
function X.wpnSample()
	local W = X.W
	if not W or #W.list == 0 then return end
	local t = now()
	if t - W.lastS < 1 / 30 then return end
	W.lastS = t
	local r = myRoot()
	if not r then return end
	for _, w in pairs(W.list) do
		if w.main and w.main.Parent and not w.gone and #w.samples < 1200 then
			local cf = r.CFrame:ToObjectSpace(w.main.CFrame)
			local last = w.samples[#w.samples]
			if not last or (last[2].Position - cf.Position).Magnitude > 0.03 or (t - Rec.t0) - last[1] > 0.5 then
				w.samples[#w.samples + 1] = { t - Rec.t0, cf }
			end
		end
	end
end
function X.recStart()
	X.chgN = 0
	X.chgStops = {}
	pcall(X.wpnStart)
	-- (the screen effects already there: a move often tweens the game's own ColorCorrection / Bloom / Blur)
	if C.Changes and C.Screen then
		X.screenD = {}
		for _, r in pairs({ LIGHT, workspace.CurrentCamera }) do
			if r then
				for _, e in pairs(r:GetChildren()) do
					if e:IsA("PostEffect") or e:IsA("Atmosphere") then
						local d = { name = e.Name, class = e.ClassName }
						X.screenD[#X.screenD + 1] = d
						pcall(X.watchChanges, e, d, Rec.t0, C.MaxLen + 5)
					end
				end
			end
		end
		local ld = { name = "Lighting", class = "Lighting", self = true }
		X.screenD[#X.screenD + 1] = ld
		pcall(X.watchChanges, LIGHT, ld, Rec.t0, C.MaxLen + 5)
		local cam = workspace.CurrentCamera
		if cam then
			local cd = { name = "Camera", class = "Camera", self = true }
			X.screenD[#X.screenD + 1] = cd
			pcall(X.watchChanges, cam, cd, Rec.t0, C.MaxLen + 5)
		end
	end
end
function X.recFinish(rec)
	for _, s in pairs(X.chgStops or {}) do pcall(s) end
	X.chgStops = {}
	if X.W then
		for _, c in pairs(X.W.conns or {}) do pcall(function() c:Disconnect() end) end
		rec.weapons = X.W.list
	end
	rec.screenChanges = X.screenD
	X.W, X.screenD = nil, nil
end

---------------------------------------------------------------------------------------------------
-- output: Combo (each swing: its input, kind, hit / miss, what it did), Dashes, Inputs, Weapons, Changes
function X.fillAnims(evs)
	local t0 = Rec.t0 or 0
	local n = 0
	for _, r in pairs(X.seenList or {}) do
		if r.who == "YOU" and not r.looped and X.ACT[r.prio] then
			local start = r.first - (r.tp or 0) / math.max(r.speed or 1, 0.05)
			local found = false
			for _, e in pairs(evs) do
				if e.cat == "ANIM" and e.who == "YOU" and not e.data.kind and e.data.id == r.id and math.abs((e.rt or 0) - start) < 0.35 then found = true break end
			end
			if not found then
				n = n + 1
				local d = { id = r.id, name = "anim " .. r.id, priority = r.prio, looped = false, speed = rd(r.speed or 1, 3), length = rd(r.len or 0, 3),
					played = rd(math.max(0, (r.last - t0) - start), 3), filled = true }
				evs[#evs + 1] = { t = t0 + start, rt = start, st = 0, cat = "ANIM", who = "YOU", model = me(), text = "▶ (seen playing) rbxassetid://" .. r.id .. " (" .. r.prio .. ")", data = d }
			end
		end
	end
	return n
end
function X.inWin(rec, from, to, pred)
	X.breathe()
	local o = {}
	for _, e in pairs(rec.events) do
		if e.rt >= from - 0.01 and e.rt < to and pred(e) then o[#o + 1] = e end
	end
	return o
end
function X.pathAt(rec, t)
	local best = nil
	for _, p in pairs(rec.path or {}) do
		if p.t <= t then best = p else break end
	end
	return best or (rec.path and rec.path[1])
end
function X.dirName(v)
	if not v or v.Magnitude < 0.5 then return "none" end
	if math.abs(v.Z) >= math.abs(v.X) then return v.Z < 0 and "front" or "back" end
	return v.X > 0 and "right" or "left"
end
function X.comboOut(rec, a, tm)
	if not C.Combo then return end
	local sw = {}
	for _, e in pairs(rec.events) do
		if e.cat == "ANIM" and e.who == "YOU" and not e.data.kind and not e.data.looped and X.ACT[e.data.priority or ""] then sw[#sw + 1] = e end
	end
	local ins = {}
	for _, e in pairs(rec.events) do if e.cat == "INPUT" and e.data.kind ~= "up" then ins[#ins + 1] = e end end
	a("\tCombo = { -- (3.12) each attack animation of yours is a swing. Kind: m1 / downslam (in the air) / uppercut (jump held) / dash / block / other;")
	a("\t\t-- ChainIndex: which M1 of the chain; Gap: since the swing before; Hit = true if anyone took damage or reacted; T in lists: seconds after the swing started;")
	a("\t\t-- Lunge: how far you moved during it (from where you stood, fwd = -Z)")
	local chain, lastM1, maxChain, chains = 0, nil, 0, {}
	local m1Gaps = {}
	for k, s in ipairs(sw) do
		local d = s.data
		local nx = sw[k + 1]
		local stop = nx and nx.rt or (s.rt + math.max(d.played or d.length or 0.6, 0.4) + 0.4)
		local inp = d.input
		if not inp then
			for _, e in pairs(ins) do
				if e.rt <= s.rt + 0.05 and e.rt >= s.rt - 0.45 then inp = { key = e.data.key, button = e.data.button, ago = rd(s.rt - e.rt, 3), air = e.data.air } end
			end
		end
		if d.air == nil and inp and inp.air ~= nil then d.air = inp.air end
		local nm = string.lower(tostring(d.name)) .. " " .. string.lower(tostring(inp and inp.button or ""))
		local key = inp and inp.key or ""
		local kind
		if any(nm, { "dash", "dodge", "roll", "evade", "sidestep" }) or key == "Q" then kind = "dash"
		elseif any(nm, { "block", "parry", "guard" }) or key == "F" then kind = "block"
		elseif any(nm, { "downslam", "down slam", "slam", "stomp", "ground" }) or d.air then kind = "downslam"
		elseif any(nm, { "uppercut", "upper", "launch" }) or d.jump then kind = "uppercut"
		elseif key == "M1" or key == "Touch" or key == "Button" or key == "ButtonR2" or key == "ButtonX" or key == "" or any(nm, { "m1", "punch", "swing", "combo", "attack", "light", "hit", "slash" }) then kind = "m1"
		else kind = "other" end
		local gap = (k > 1) and (s.rt - sw[k - 1].rt) or nil
		if kind == "m1" or kind == "downslam" or kind == "uppercut" then
			if lastM1 and s.rt - lastM1 <= C.ComboGap then
				chain = chain + 1
				m1Gaps[#m1Gaps + 1] = rd(s.rt - lastM1, 3)
			else
				if chain > 0 then chains[#chains + 1] = chain end
				chain = 1
			end
			lastM1 = s.rt
			maxChain = math.max(maxChain, chain)
		end
		local hits = X.inWin(rec, s.rt, stop, function(e) return e.cat == "HIT" and e.who ~= "YOU" and (e.data.amount or 0) > 0 end)
		local reacts = X.inWin(rec, s.rt, stop, function(e) return e.cat == "ANIM" and e.victim and not e.data.kind end)
		local kb = X.inWin(rec, s.rt, stop, function(e) return e.victim and ((e.cat == "VELOCITY" and e.data.localVelocity) or (e.cat == "MOVE" and e.data.kind ~= "end")) end)
		local snds = X.inWin(rec, s.rt, stop, function(e) return e.cat == "SOUND" and not e.victim end)
		local fxs = X.inWin(rec, s.rt, stop, function(e) return e.cat == "VFX" and (not e.data.kind or e.data.kind == "emit") end)
		local hbs = X.inWin(rec, s.rt, stop, function(e) return e.cat == "HITBOX" end)
		local mks = X.inWin(rec, s.rt, stop, function(e) return e.cat == "MARKER" and e.who == "YOU" end)
		local wps = X.inWin(rec, s.rt, stop, function(e) return e.cat == "WEAPON" end)
		local p0, p1 = X.pathAt(rec, s.rt), X.pathAt(rec, stop)
		local lunge = (p0 and p1 and p0.cf and p1.cf) and p0.cf:ToObjectSpace(p1.cf).Position or Vector3.zero
		local hit = #hits > 0 or #reacts > 0
		a(string.format("\t\t{ N = %d, Kind = %q, ChainIndex = %s, At = %s, Gap = %s, Until = %s, Input = %s, Button = %s, InputBefore = %s, Air = %s, JumpHeld = %s, State = %q, MoveDir = %s,",
			k, kind, (kind == "m1" or kind == "downslam" or kind == "uppercut") and tostring(chain) or "nil", tm(s.rt), gap and fn(gap, 3) or "nil", tm(stop),
			qs(key), qs(inp and inp.button or ""), inp and fn(inp.ago or 0, 3) or "nil", tostring(d.air or false), tostring(d.jump or false), d.hstate or "?",
			d.moveDir and v3l(d.moveDir) or "nil"))
		a(string.format("\t\t\tAnim = \"rbxassetid://%s\", Name = %s, Priority = %q, Length = %s, Speed = %s, Played = %s, Hit = %s, Lunge = %s,",
			tostring(d.id), qs(d.name), d.priority or "?", fn(d.length or 0, 3), fn(d.speed or 1, 3), fn(d.played or 0, 3), tostring(hit), v3l(lunge)))
		local function L2(title, list, f)
			local o = {}
			for _, e in pairs(list) do if #o < 40 then o[#o + 1] = f(e) end end
			a("\t\t\t" .. title .. " = { " .. table.concat(o, ", ") .. " },")
		end
		L2("Hits", hits, function(e) return string.format("{ T = %s, Target = %s, Amount = %s }", fn(e.rt - s.rt, 3), qs(e.data.target or e.who), fn(e.data.amount or 0, 2)) end)
		L2("Reactions", reacts, function(e) return string.format("{ T = %s, Who = %s, Anim = \"rbxassetid://%s\", Name = %s }", fn(e.rt - s.rt, 3), qs(e.who), tostring(e.data.id), qs(e.data.name)) end)
		L2("Knockback", kb, function(e) return string.format("{ T = %s, Who = %s, LocalVelocity = %s }", fn(e.rt - s.rt, 3), qs(e.who), e.data.localVelocity and v3l(e.data.localVelocity) or "nil") end)
		L2("Sounds", snds, function(e) return string.format("{ T = %s, Id = \"rbxassetid://%s\", Name = %s, Volume = %s }", fn(e.rt - s.rt, 3), tostring(e.data.id), qs(e.data.name), fn(e.data.volume or 0, 2)) end)
		L2("Effects", fxs, function(e)
			if e.data.kind == "emit" then return string.format("{ T = %s, Emit = %s, Total = %s }", fn(e.rt - s.rt, 3), qs(e.data.root), fn(e.data.total or 0)) end
			return string.format("{ T = %s, Name = %s, Folder = %s, Offset = %s }", fn(e.rt - s.rt, 3), qs(e.data.name), qs(e.data.folder or "?"), e.data.offsetCF and cfl(e.data.offsetCF) or "nil")
		end)
		L2("Hitboxes", hbs, function(e) return string.format("{ T = %s, Name = %s, Size = %s, Offset = %s }", fn(e.rt - s.rt, 3), qs(e.data.name), e.data.size and v3l(e.data.size) or "nil", e.data.offsetCF and cfl(e.data.offsetCF) or "nil") end)
		L2("Markers", mks, function(e) return string.format("{ T = %s, Name = %s }", fn(e.rt - s.rt, 3), qs(e.data.name or "?")) end)
		L2("Weapon", wps, function(e) return string.format("{ T = %s, Text = %s }", fn(e.rt - s.rt, 3), qs(e.text)) end)
		a("\t\t},")
	end
	if chain > 0 then chains[#chains + 1] = chain end
	local cl = {}
	for _, x in pairs(chains) do cl[#cl + 1] = tostring(x) end
	local gl = {}
	for _, x in pairs(m1Gaps) do gl[#gl + 1] = fn(x, 3) end
	local lastEnd = 0
	if #sw > 0 then local s = sw[#sw] lastEnd = s.rt + (s.data.played or s.data.length or 0) end
	a(string.format("\t\tChainLength = %d, Chains = { %s }, M1Gaps = { %s }, AfterLast = %s, -- (Chains: swings per chain - its M1s and the downslam / uppercut ending it; AfterLast: from the last swing's end to the end of the recording - the reset / endlag)",
		maxChain, table.concat(cl, ", "), table.concat(gl, ", "), fn(math.max(0, rec.duration - lastEnd), 3)))
	a("\t},")
	-- dashes: a dash input, or a dash animation, and the burst of speed that came with it
	a("\tDashes = { -- (3.12) Direction: front / back / left / right of where you faced; Distance: studs covered; from the speed burst after the input")
	local ph = phases(rec.path or {})
	local used = {}
	local function dash1(at, why, anim)
		for _, p in pairs(ph) do
			if not used[p] and p.from >= at - 0.15 and p.from <= at + 0.4 then
				used[p] = true
				local p0, p1 = X.pathAt(rec, p.from), X.pathAt(rec, p.to)
				local disp = (p0 and p1 and p0.cf and p1.cf) and p0.cf:ToObjectSpace(p1.cf).Position or Vector3.zero
				local snds = X.inWin(rec, at - 0.05, p.to + 0.2, function(e) return e.cat == "SOUND" and not e.victim end)
				local fxs = X.inWin(rec, at - 0.05, p.to + 0.2, function(e) return e.cat == "VFX" and not e.data.kind end)
				local so, fo = {}, {}
				for _, e in pairs(snds) do so[#so + 1] = string.format("{ T = %s, Id = \"rbxassetid://%s\" }", fn(e.rt - at, 3), tostring(e.data.id)) end
				for _, e in pairs(fxs) do fo[#fo + 1] = string.format("{ T = %s, Name = %s }", fn(e.rt - at, 3), qs(e.data.name)) end
				a(string.format("\t\t{ At = %s, Trigger = %s, Direction = %q, LocalVelocity = %s, PeakSpeed = %s, Starts = %s, Duration = %s, Distance = %s, Displacement = %s, Anim = %s, Sounds = { %s }, Effects = { %s } },",
					tm(at), qs(why), X.dirName(p.dir), v3l(p.dir or Vector3.zero), fn(p.peak, 2), fn(p.from - at, 3), fn(p.to - p.from, 3), fn(Vector3.new(disp.X, 0, disp.Z).Magnitude, 2),
					v3l(disp), anim and ("\"rbxassetid://" .. tostring(anim.data.id) .. "\"") or "nil", table.concat(so, ", "), table.concat(fo, ", ")))
				return true
			end
		end
	end
	for _, e in pairs(rec.events) do
		if e.cat == "INPUT" and e.data.kind ~= "up" and (e.data.key == "Q" or e.data.key == "ButtonB" or any(e.data.button or "", { "dash", "dodge", "roll" })) then
			local an = nil
			for _, s in pairs(sw) do if s.rt >= e.rt - 0.05 and s.rt <= e.rt + 0.4 then an = s break end end
			dash1(e.rt, "input " .. tostring(e.data.button or e.data.key), an)
		end
	end
	for _, s in pairs(sw) do
		if any(s.data.name or "", { "dash", "dodge", "roll", "evade" }) then dash1(s.rt, "animation " .. tostring(s.data.name), s) end
	end
	a("\t},")
	a("\tInputs = { -- (3.12) your keys / clicks / taps (Button: the on-screen button it was on), Held: how long it was held")
	for _, e in pairs(rec.events) do
		if e.cat == "INPUT" then
			a(string.format("\t\t{ At = %s, Kind = %q, Key = %s, Button = %s, Air = %s%s%s },", tm(e.rt), e.data.kind or "?", qs(e.data.key or ""), qs(e.data.button or ""),
				tostring(e.data.air or false), e.data.held and (", Held = " .. fn(e.data.held, 3)) or "", e.data.proc and ", GameProcessed = true" or ""))
		end
	end
	a("\t},")
end
function X.chgList(a, ind, L, t0)
	a(ind .. "Changes = { -- { T (s after it appeared), Path in it, Property, Value } - CFrames of parts: from where you started; \"+\" / \"-\": added / removed")
	for _, c in pairs(L or {}) do a(ind .. "\t" .. X.chgLua(c) .. ",") end
	a(ind .. "},")
end
function X.wpnOut(rec, a, tm)
	a("\tWeapons = { -- (3.12) what you held. Joint: how it's attached (C0 / C1); FromLimb / FromRoot: where its main part sits; Swing: its main part from your root over time { T, CFrame }")
	for _, w in pairs(rec.weapons or {}) do
		a(string.format("\t\t{ Name = %s, Class = %q, Path = %s, Main = %s, Limb = %s, Hand = %s, Size = %s, Parts = %d, AccessoryType = %s, Since = %s%s,",
			qs(w.name), w.class, qs(w.path), qs(w.mainName or "?"), qs(w.limb and w.limb.Name or ""), qs(w.hand or ""), w.size and v3l(w.size) or "nil", w.parts or 0,
			qs(w.accType or ""), fn(math.max(0, (w.since or Rec.t0) - (Rec.t0 or 0)), 3), w.gone and (", Removed = " .. fn(w.gone - (Rec.t0 or 0), 3)) or ""))
		if w.jinfo then
			a(string.format("\t\t\tJoint = { Class = %q, Name = %s, Parent = %s, Part0 = %s, Part1 = %s, C0 = %s, C1 = %s },", w.jinfo.class, qs(w.jinfo.name), qs(w.jinfo.parent),
				qs(w.jinfo.part0), qs(w.jinfo.part1), w.jinfo.c0 and X.lit(w.jinfo.c0) or "nil", w.jinfo.c1 and X.lit(w.jinfo.c1) or "nil"))
		end
		a(string.format("\t\t\tFromLimb = %s, FromRoot = %s,", w.fromLimb and X.lit(w.fromLimb) or "nil", w.fromRoot and X.lit(w.fromRoot) or "nil"))
		local ms = {}
		for _, x in pairs(w.meshes or {}) do ms[#ms + 1] = mLua(x) end
		a("\t\t\tMeshes = { " .. table.concat(ms, ", ") .. " },")
		local fx = {}
		for _, x in pairs(w.fx or {}) do fx[#fx + 1] = qs(x) end
		a("\t\t\tEffectsInIt = { " .. table.concat(fx, ", ") .. " },")
		local sl = {}
		for _, s in pairs(w.samples or {}) do sl[#sl + 1] = "{ " .. fn(s[1], 3) .. ", " .. X.lit(s[2]) .. " }" end
		a("\t\t\tSwing = { " .. table.concat(sl, ", ") .. " },")
		if w.d then X.chgList(a, "\t\t\t", w.d.changes, 0) end
		if w.jd and w.jd.changes and #w.jd.changes > 0 then
			a("\t\t\tJointChanges = {")
			for _, c in pairs(w.jd.changes) do a("\t\t\t\t" .. X.chgLua(c) .. ",") end
			a("\t\t\t},")
		end
		if w.d and w.d.tree then
			a("\t\t\tBuilder = function() -- (needs the N / NS / CS / REF helpers from Builders)")
			a("\t\t\t\treturn " .. string.gsub(X.treeLua(w.d.tree, "\t\t\t\t"), "^%s+", ""))
			a("\t\t\tend,")
		end
		a("\t\t},")
	end
	a("\t},")
	a("\tWeaponEvents = {")
	for _, e in pairs(rec.events) do
		if e.cat == "WEAPON" then a(string.format("\t\t{ At = %s, Kind = %q, Text = %s },", tm(e.rt), e.data.kind or "?", qs(e.text))) end
	end
	a("\t},")
end
function X.changesOut(rec, a, tm)
	a("\tEffectChanges = { -- (3.12) everything done to each effect after it appeared, frame by frame (30/s at most per property): tweens, emitters on / off, colours, sizes, moves")
	for _, e in pairs(rec.events) do
		if e.cat == "VFX" and not e.data.kind and e.data.changes and #e.data.changes > 0 then
			a(string.format("\t\t{ At = %s, Effect = %s, Folder = %s,", tm(e.rt), qs(e.data.name), qs(e.data.folder or "?")))
			X.chgList(a, "\t\t\t", e.data.changes)
			a("\t\t},")
		end
	end
	a("\t},")
	a("\tScreenChanges = { -- (3.12) the screen effects (ColorCorrection, Bloom, Blur ...), Lighting and the camera, changed during the move")
	for _, e in pairs(rec.events) do
		if e.cat == "SCREEN" and e.data.kind == "added" and e.data.changes and #e.data.changes > 0 then
			a(string.format("\t\t{ At = %s, Added = %s, Class = %q,", tm(e.rt), qs(e.data.name), e.data.class or "?"))
			X.chgList(a, "\t\t\t", e.data.changes)
			a("\t\t},")
		end
	end
	for _, d in pairs(rec.screenChanges or {}) do
		if d.changes and #d.changes > 0 then
			a(string.format("\t\t{ Existing = %s, Class = %q, -- (T: from the start of the recording)", qs(d.name), d.class))
			X.chgList(a, "\t\t\t", d.changes)
			a("\t\t},")
		end
	end
	a("\t},")
end

---------------------------------------------------------------------------------------------------
local Out = {}
X.Out = Out
-- consecutive copies of one remote (same remote + label) within 0.75s of each other -> one line with a count
function Out.remotes(rec)
	local o, last = {}, nil
	for _, e in pairs(rec.events) do
		if e.cat == "REMOTE" or e.cat == "REPLICATION" then
			local key = tostring(e.data.remote) .. "|" .. tostring(e.data.label)
			if last and last.key == key and e.rt - last.lastT <= 0.75 then
				last.n = last.n + 1
				last.lastT = e.rt
			else
				last = { ev = e, key = key, n = 1, lastT = e.rt }
				o[#o + 1] = last
			end
		end
	end
	return o
end
-- the same damage to the same target within 0.03s is one hit seen twice (a copy of their character)
function Out.hits(rec, pred)
	local o, last = {}, {}
	for _, e in pairs(rec.events) do
		if e.cat == "HIT" and (not pred or pred(e)) then
			local k = tostring(e.data.target) .. "|" .. tostring(e.data.amount)
			if not (last[k] and e.rt - last[k] <= 0.03) then o[#o + 1] = e end
			last[k] = e.rt
		end
	end
	return o
end
-- everything that happens while each of your animations plays, timed from that animation's start
-- (lag moves an animation and the effects the server sent with it together - these gaps are what to copy)
local RELCATS = { SOUND = true, VFX = true, EFFECT = true, HIT = true, MOVE = true, CAMERA = true, MARKER = true, HITBOX = true, TWEEN = true }
function Out.relative(rec)
	local o = {}
	for _, a in pairs(rec.events) do
		if a.cat == "ANIM" and a.who == "YOU" and not a.data.kind and (a.data.played or 0) >= 0.3 then
			X.breathe()
			local lst = {}
			local stop = a.rt + (a.data.played or 0) + 0.05
			for _, e in pairs(rec.events) do
				if e ~= a and e.rt >= a.rt - 0.01 and e.rt <= stop and #lst < 160 then
					local ok = RELCATS[e.cat] and (e.cat ~= "MARKER" or e.who == "YOU")
					if e.cat == "ANIM" and e.who ~= "YOU" and not e.data.kind then ok = true end
					if e.cat == "VFX" and e.data.kind and e.data.kind ~= "emit" then ok = false end
					if ok then lst[#lst + 1] = e end
				end
			end
			o[#o + 1] = { anim = a, events = lst }
		end
	end
	return o
end
local function evFilter(rec, o)
	local l = {}
	for _, ev in pairs(rec.events) do
		if SHOW[ev.cat] and (not o or not o.vicOnly or ev.victim) and (not o or not o.youOnly or ev.who == "YOU" or ev.who == "WORLD") then
			if not o or not o.search or o.search == "" or string.find(string.lower(ev.text .. " " .. ev.who), string.lower(o.search), 1, true) then
				l[#l + 1] = ev
			end
		end
	end
	return l
end
local function infer(rec)
	local hits = {}
	for _, ev in pairs(rec.events) do
		if (ev.cat == "HIT" and ev.data.offset and (ev.data.amount or 0) > 0) or (ev.cat == "HITBOX" and ev.data.kind == "touch" and ev.data.victim and ev.data.offset) then
			hits[#hits + 1] = ev
		end
	end
	local cl = {}
	for _, h in pairs(hits) do
		local c = cl[#cl]
		if c and h.rt - c.last <= 0.08 then
			c.hits[#c.hits + 1] = h
			c.last = h.rt
		else
			cl[#cl + 1] = { first = h.rt, last = h.rt, hits = { h } }
		end
	end
	local o = {}
	for _, c in pairs(cl) do
		local sum = Vector3.new()
		for _, h in pairs(c.hits) do sum = sum + h.data.offset end
		local cen = sum / #c.hits
		local ext = Vector3.new()
		for _, h in pairs(c.hits) do
			local d = h.data.offset - cen
			local half = (h.data.size or h.data.victimExtents or Vector3.new(4, 5, 2)) / 2
			ext = Vector3.new(math.max(ext.X, math.abs(d.X) + half.X), math.max(ext.Y, math.abs(d.Y) + half.Y), math.max(ext.Z, math.abs(d.Z) + half.Z))
		end
		local size = Vector3.new(math.max(ext.X * 2, 4), math.max(ext.Y * 2, 5), math.max(ext.Z * 2, 4))
		local dmg, names, srcs = 0, {}, {}
		for _, h in pairs(c.hits) do
			dmg = dmg + (h.data.amount or 0)
			local tg = h.data.target or h.data.victim
			if tg and not table.find(names, tg) then names[#names + 1] = tg end
			if h.cat == "HITBOX" and not table.find(srcs, h.data.name) then srcs[#srcs + 1] = h.data.name end
		end
		o[#o + 1] = { at = c.first, offset = cen, size = size, hits = #c.hits, damage = dmg, targets = names, sources = srcs }
	end
	return o
end
local function seqLua(s)
	if not s then return "nil" end
	if s.kind == "color3" then return string.format("Color3.fromRGB(%d, %d, %d)", s.rgb[1], s.rgb[2], s.rgb[3]) end
	if s.kind == "enum" then return "Enum." .. tostring(s.enumType) .. "." .. tostring(s.value) end
	if s.kind == "number" then
		local o = {}
		for _, k in pairs(s.keypoints) do o[#o + 1] = string.format("NumberSequenceKeypoint.new(%s, %s, %s)", fn(k.time, 4), fn(k.value, 4), fn(k.envelope, 4)) end
		return "NumberSequence.new({ " .. table.concat(o, ", ") .. " })"
	end
	if s.kind == "color" then
		local o = {}
		for _, k in pairs(s.keypoints) do
			local c = k.rgb or { 255, 255, 255 }
			o[#o + 1] = string.format("ColorSequenceKeypoint.new(%s, Color3.fromRGB(%d, %d, %d))", fn(k.time, 4), c[1], c[2], c[3])
		end
		return "ColorSequence.new({ " .. table.concat(o, ", ") .. " })"
	end
	if s.kind == "range" then return string.format("NumberRange.new(%s, %s)", fn(s.min, 4), fn(s.max, 4)) end
	return "nil"
end
local function emitLua(e, v)
	local o = {}
	local function a(s) o[#o + 1] = s end
	a(string.format("\t\tlocal %s = Instance.new(%q)", v, e.class))
	a(string.format("\t\t%s.Name = %s", v, qs(e.name)))
	local skip = { class = true, name = true, assets = true, colors = true, hostName = true, hostClass = true, hostPath = true,
		hostSize = true, hostMaterial = true, hostTransparency = true, hostColor = true, hostColorRgb = true, hostShape = true,
		hostOffset = true, hostParent = true, hostTexture = true, hostMeshId = true, attributes = true }
	for k, x in pairs(e) do
		if not skip[k] then
			if type(x) == "table" and x.kind then
				a(string.format("\t\t%s.%s = %s", v, k, seqLua(x)))
			elseif type(x) == "table" and #x == 3 and type(x[1]) == "number" then
				a(string.format("\t\t%s.%s = Vector3.new(%s, %s, %s)", v, k, fn(x[1], 3), fn(x[2], 3), fn(x[3], 3)))
			elseif type(x) == "table" and x.path then
				a(string.format("\t\t-- %s.%s = %s (%s)", v, k, x.path, x.class or "?"))
			elseif type(x) == "number" then
				a(string.format("\t\t%s.%s = %s", v, k, fn(x, 4)))
			elseif type(x) == "string" then
				if isAsset(k, x) then a(string.format("\t\t%s.%s = %s", v, k, qs(x))) else a(string.format("\t\t-- %s.%s = %s", v, k, qs(x))) end
			elseif type(x) == "boolean" then
				a(string.format("\t\t%s.%s = %s", v, k, tostring(x)))
			end
		end
	end
	for k, x in pairs(e.attributes or {}) do
		if type(x) == "number" or type(x) == "boolean" or type(x) == "string" then
			a(string.format("\t\t%s:SetAttribute(%s, %s)", v, qs(k), type(x) == "string" and qs(x) or tostring(x)))
		end
	end
	return table.concat(o, "\n")
end
local function div() return string.rep("─", 24) .. " HIT " .. string.rep("─", 24) end

function Out.timeline(rec, o)
	X.breathe()
	local L = { string.format("MOVE #%d · %s · %ss · %d events · %s", rec.index, rec.name, fn(rec.duration, 3), #rec.events, rec.when),
		string.format("you: %s · victims: %s · started by %s · start speed %s, peak %s", rec.character, #rec.victims > 0 and table.concat(rec.victims, ", ") or "none",
			rec.startReason or "?", fn(rec.startSpd or 0, 1), fn(rec.peak or 0, 1)) }
	if rec.startup then L[#L + 1] = string.format("startup %ss, hit at %ss", fn(rec.startup, 3), fn(rec.startup, 3)) end
	L[#L + 1] = string.rep("─", 72)
	local shown = false
	for _, ev in evFilter(rec, o) do
		if rec.startup and not shown and ev.rt >= rec.startup then
			L[#L + 1] = div()
			shown = true
		end
		L[#L + 1] = string.format("%+8.3f  %-10s %-10s %s", ev.rt, ev.cat, string.sub(ev.who, 1, 10), ev.text)
	end
	return table.concat(L, "\n")
end

function Out.summary(rec)
	local L = {}
	local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
	a(string.format("MOVE #%d · %s · %ss · you: %s · victims: %s", rec.index, rec.name, fn(rec.duration, 3), rec.character, #rec.victims > 0 and table.concat(rec.victims, ", ") or "none"))
	a("game adapter: " .. GAME.name .. " · tween/emit hooks: " .. (HK.installed and "on" or "off (executor has no hookmetamethod)"))
	if GAME.name == "RED" or GAME.name == "NB" then pcall(X.redOut, rec, a) end
	if rec.net then
		a(string.format("net: ping %sms (%s-%s, jitter %s) · %s fps · things the server sent reach you ~%sms late: the times are as your screen saw them; the \"timed against your animations\" section cancels that lag out",
			fn(rec.net.ping, 0), fn(rec.net.min, 0), fn(rec.net.max, 0), fn(rec.net.jitter, 0), fn(rec.net.fps, 0), fn(rec.net.ping / 2, 0)))
		if rec.net.hitches and #rec.net.hitches > 0 then
			local hs = {}
			for _, h in pairs(rec.net.hitches) do hs[#hs + 1] = fn(h[1], 2) .. "s(" .. math.floor(h[2] * 1000) .. "ms)" end
			a("  ⚠ frame hitches while recording (" .. fn(rec.net.avgFps or 0, 0) .. " fps avg) - times near these are less exact: " .. table.concat(hs, " "))
		end
		a(string.format("  other characters' MOVEMENT (knockback, pulls) shows ~%sms later still (Roblox smooths their physics): subtract that from victim velocity / track times",
			fn(rec.net.ping / 2 + 100, 0)))
	end
	local function sect(title, pred, f)
		local it = {}
		for _, ev in pairs(rec.events) do if pred(ev) then it[#it + 1] = f(ev) end end
		if #it > 0 then
			a("")
			a("■ " .. title .. " (" .. #it .. ")")
			for _, s in pairs(it) do a("  " .. s) end
		end
	end
	local function at(e) return string.format("%6.3f", e.rt) end
	local function st(e) return rec.startup ~= nil and e.phase == "startup" end
	local function ht(e) return rec.startup == nil or e.phase == "hit" end
	if rec.startup then
		sect("Startup · animations", function(e) return st(e) and e.cat == "ANIM" and e.who == "YOU" and not e.data.kind end, function(e)
			return at(e) .. "  rbxassetid://" .. e.data.id .. " " .. e.data.name
		end)
		sect("Startup · other", function(e) return st(e) and (e.cat == "VFX" or e.cat == "SOUND" or e.cat == "HITBOX" or e.cat == "VELOCITY" or e.cat == "MOVE") end, function(e)
			return at(e) .. "  " .. e.cat .. "  " .. e.text
		end)
		a("")
		a(div())
	end
	sect("Your animations", function(e) return ht(e) and e.cat == "ANIM" and e.who == "YOU" and not e.data.kind end, function(e)
		local mk = {}
		for _, m in pairs(e.data.markers or {}) do mk[#mk + 1] = m.name .. "@" .. fn(m.time, 3) end
		return string.format("%s  rbxassetid://%s  %s  speed %s  length %ss  played %ss%s", at(e), e.data.id, e.data.name, fn(e.data.speed),
			fn(e.data.length or 0, 3), fn(e.data.played or 0, 3), #mk > 0 and ("  markers: " .. table.concat(mk, ", ")) or "")
	end)
	sect("Animation events", function(e) return ht(e) and (e.cat == "MARKER" or (e.cat == "ANIM" and e.data.kind)) end, function(e) return at(e) .. "  " .. e.who .. "  " .. e.text end)
	sect("Velocity", function(e) return ht(e) and e.cat == "VELOCITY" end, function(e) return at(e) .. "  " .. e.who .. "  " .. e.text end)
	sect("Sounds", function(e) return ht(e) and e.cat == "SOUND" end, function(e)
		return string.format("%s  rbxassetid://%s  %s  vol %s pitch %s  on %s%s", at(e), e.data.id, e.data.name, fn(e.data.volume), fn(e.data.speed), e.data.parent,
			e.data.played and ("  (" .. fn(e.data.played, 2) .. "s)") or "")
	end)
	sect("Effects", function(e) return ht(e) and e.cat == "VFX" and not e.data.kind end, function(e)
		local d = e.data
		local em = {}
		for _, x in pairs(d.emitters or {}) do em[#em + 1] = x.name .. "{" .. eText(x) .. "}" end
		local ms, as, co = {}, {}, {}
		for _, x in pairs(d.meshes or {}) do ms[#ms + 1] = mText(x) end
		for _, x in pairs(d.assets or {}) do as[#as + 1] = x.property .. "=" .. tostring(x.id or x.raw) end
		for _, x in pairs(d.colors or {}) do co[#co + 1] = tostring(x.hex) end
		return string.format("%s  %s '%s' in %s host %s%s%s%s%s%s%s", at(e), d.class, d.name, d.path, d.size and v3s(d.size) or "?",
			#em > 0 and ("  emitters " .. table.concat(em, " ")) or "", #ms > 0 and ("  meshes " .. table.concat(ms, ", ")) or "",
			#as > 0 and ("  assets " .. table.concat(as, ", ")) or "", #co > 0 and ("  colors " .. table.concat(co, " ")) or "",
			d.offset and ("  at " .. v3s(d.offset)) or "", d.lifetime and ("  lived " .. fn(d.lifetime, 2) .. "s") or "")
	end)
	sect("Effect calls", function(e) return e.cat == "EFFECT" end, function(e) return at(e) .. "  " .. e.who .. "  " .. e.text end)
	sect(":Emit calls", function(e) return e.cat == "VFX" and e.data.kind == "emit" end, function(e) return at(e) .. "  " .. e.text end)
	sect("Tweens", function(e) return e.cat == "TWEEN" or (e.cat == "SCREEN" and e.data.kind == "tween") end, function(e) return at(e) .. "  " .. e.text end)
	do
		local seen, any2 = {}, false
		for _, ev in pairs(rec.events) do
			if ev.cat == "EFFECT" and ev.data.templates and not seen[ev.data.assets] then
				seen[ev.data.assets] = true
				if not any2 then a("") a("■ Effect templates (asset folders the server handed the effect module)") any2 = true end
				a("  " .. ev.data.module .. "." .. ev.data.func .. " ← " .. tostring(ev.data.assets) .. (ev.data.saved and ("  [cloned: " .. ev.data.saved .. "]") or ""))
				for _, t in pairs(ev.data.templates) do
					local d = t.d
					if t.sound then
						a(string.format("    %s  Sound rbxassetid://%s vol %s pitch %s", t.path, tostring(t.sound.id), fn(t.sound.volume), fn(t.sound.speed)))
					elseif t.anim then
						a(string.format("    %s  Animation rbxassetid://%s", t.path, tostring(t.anim)))
					elseif d then
						local em = {}
						for _, x in pairs(d.emitters or {}) do em[#em + 1] = x.name .. "{" .. eText(x) .. "}" end
						for _, x in pairs(d.beams or {}) do em[#em + 1] = "beam " .. x.name .. "{" .. eText(x) .. "}" end
						for _, x in pairs(d.trails or {}) do em[#em + 1] = "trail " .. x.name .. "{" .. eText(x) .. "}" end
						local ms = {}
						for _, x in pairs(d.meshes or {}) do ms[#ms + 1] = mText(x) end
						a(string.format("    %s  %s size %s%s%s", t.path, t.class, d.size and v3s(d.size) or "?", #ms > 0 and ("  meshes " .. table.concat(ms, ", ")) or "",
							#em > 0 and ("  " .. table.concat(em, " ")) or ""))
					else
						a("    " .. t.path .. "  " .. t.class .. "  (describe failed: " .. tostring(t.err) .. ")")
					end
				end
			end
		end
	end
	sect("Hitbox parts", function(e) return ht(e) and e.cat == "HITBOX" and e.data.kind ~= "touch" end, function(e)
		return string.format("%s  '%s' (%s/%s) size %s offset %s%s", at(e), e.data.name, e.data.hitboxKind, e.data.kind or "add", e.data.size and v3s(e.data.size) or "?",
			e.data.offset and v3s(e.data.offset) or "?", e.data.lifetime and ("  lived " .. fn(e.data.lifetime, 3) .. "s") or "")
	end)
	sect("Hitbox touches", function(e) return e.cat == "HITBOX" and e.data.kind == "touch" end, function(e)
		return at(e) .. "  '" .. e.data.name .. "' touched " .. e.data.touched .. (e.data.victim and (" [VICTIM " .. e.data.victim .. "]") or "") ..
			" offset " .. (e.data.offset and v3s(e.data.offset) or "?") .. " " .. fn(e.data.distance or 0, 1) .. " studs"
	end)
	local inf = infer(rec)
	if #inf > 0 then
		a("")
		a("■ Inferred hitboxes (" .. #inf .. ")")
		for _, h in pairs(inf) do a(string.format("  %6.3f offset %s size ≥ %s %d contact(s) %s dmg on %s", h.at, v3s(h.offset), v3s(h.size), h.hits, fn(h.damage, 1), table.concat(h.targets, ", "))) end
	end
	sect("Movement", function(e) return ht(e) and e.cat == "MOVE" end, function(e) return at(e) .. "  " .. e.who .. "  " .. e.text end)
	if #rec.path > 1 then
		a("")
		a("■ Your displacement: " .. dw(rec.path[#rec.path].pos) .. "  (fwd = -Z)")
	end
	do
		local hs = Out.hits(rec)
		if #hs > 0 then
			a("")
			a("■ Damage (" .. #hs .. ")")
			for _, e in pairs(hs) do a("  " .. at(e) .. "  " .. e.text) end
		end
	end
	if #rec.victims > 0 then
		a("")
		a("■ Victims")
		for n, i in pairs(rec.vinfo or {}) do
			a(string.format("  %s — first %ss, closest %s, peak speed %s, hp %s/%s, by %s", n, fn(i.firstAt or 0, 2), fn(i.minDist or 0, 1),
				fn(i.peak or 0, 1), fn(i.hp or 0, 1), fn(i.maxhp or 0, 1), table.concat(i.reasons or {}, "+")))
			for _, h in pairs(X.holds(i.track or {})) do
				a(string.format("    held %s–%ss at %s from you (%s studs), facing %s°%s", fn(h.from, 2), fn(h.to, 2), dw(h.rel), fn(h.dist or 0, 1), fn(h.yaw or 0, 0),
					h.carried > 0.5 and (" - carried " .. fn(h.carried, 1) .. " studs with you") or ""))
			end
		end
	end
	sect("Victim reactions", function(e) return e.victim and (e.cat == "ANIM" or e.cat == "STATE" or e.cat == "VELOCITY") end, function(e) return at(e) .. "  " .. e.who .. "  " .. e.text end)
	sect("Grabs (welds / constraints between characters)", function(e) return e.cat == "MOVE" and (e.data.kind == "weld" or e.data.kind == "weldEnd") end, function(e) return at(e) .. "  " .. e.text end)
	sect("Your states", function(e) return e.who == "YOU" and e.cat == "STATE" end, function(e) return at(e) .. "  " .. e.text end)
	sect("Camera", function(e) return e.cat == "CAMERA" end, function(e) return at(e) .. "  " .. e.text end)
	sect("Screen", function(e) return e.cat == "SCREEN" end, function(e) return at(e) .. "  " .. e.text end)
	do
		local gs = Out.remotes(rec)
		if #gs > 0 then
			a("")
			a("■ Remotes (" .. #gs .. ")")
			for _, g2 in pairs(gs) do
				a("  " .. at(g2.ev) .. "  " .. g2.ev.text .. (g2.n > 1 and ("  ×" .. g2.n .. " until " .. fn(g2.lastT, 3)) or ""))
			end
		end
	end
	for _, R in pairs(Out.relative(rec)) do
		if #R.events > 0 then
			a("")
			a(string.format("■ Timed against your animation %s rbxassetid://%s (starts %ss, plays %ss)", R.anim.data.name, R.anim.data.id, fn(R.anim.rt, 3), fn(R.anim.data.played or 0, 3)))
			for _, e in pairs(R.events) do
				a(string.format("  +%6.3f  %-7s %-10s %s", e.rt - R.anim.rt, e.cat, string.sub(e.who, 1, 10), string.sub(e.text, 1, 140)))
			end
		end
	end
	return table.concat(L, "\n")
end

function Out.moveTable(rec)
	local L = {}
	local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
	local function tm(t) return fn(math.max(t, 0), 3) end
	a("-- Move #" .. rec.index .. " · " .. rec.name .. " · " .. rec.when)
	a("-- times from start · offsets/velocities local to you (fwd = -Z) · game adapter: " .. GAME.name)
	a("-- victims: FromYou = where they are from you right now; FromStart = from where you stood when the move began")
	if rec.net then
		a(string.format("-- net: ping %sms (jitter %s) - server-sent things reached this screen ~%sms late; use AnimRelative for exact gaps",
			fn(rec.net.ping, 0), fn(rec.net.jitter, 0), fn(rec.net.ping / 2, 0)))
	end
	if rec.startup then a("-- ADVANCED: startup ends at " .. tm(rec.startup) .. "s, Phase = \"hit\" from there") end
	a("return {")
	a("\tIndex = " .. rec.index .. ",")
	if rec.net then
		local hs = {}
		for _, h in pairs(rec.net.hitches or {}) do hs[#hs + 1] = "{ " .. fn(h[1], 3) .. ", " .. fn(h[2], 3) .. " }" end
		a(string.format("\tNet = { PingMs = %s, MinMs = %s, MaxMs = %s, JitterMs = %s, OneWayMs = %s, AvgFps = %s, Hitches = { %s } }, -- (hitch: at, frame length)", fn(rec.net.ping, 1), fn(rec.net.min, 1),
			fn(rec.net.max, 1), fn(rec.net.jitter, 1), fn(rec.net.ping / 2, 1), fn(rec.net.avgFps or rec.net.fps, 0), table.concat(hs, ", ")))
	end
	a("\tName = " .. qs(rec.name) .. ",")
	a("\tDuration = " .. tm(rec.duration) .. ",")
	if rec.startup then a("\tStartupDuration = " .. tm(rec.startup) .. ",") end
	a("\tStartLocalVelocity = " .. v3l(rec.startVel or Vector3.zero) .. ",")
	-- (3.11) how your character is animated here - if Animations stays empty, this says why
	a("\tAnimSetup = " .. string.format("%q", rec.animSetup or X.animSetup()) .. ",")
	if rec.focus then a(string.format("\tCombatMode = { Kind = %q, Label = %q, Hit = %s },", rec.focus.kind, rec.focus.label, tostring(rec.focus.hit or false))) end
	-- (3.11) every animation seen playing, straight from the Animators (FirstAt / LastAt: seconds from the start)
	a("\tAllTracks = { -- every animation seen playing on you / them (polled from their Animators every 0.1s)")
	for _, r in pairs(rec.allTracks or {}) do
		a(string.format("\t\t{ Who = %q, Id = \"rbxassetid://%s\", FirstAt = %s, LastAt = %s, Priority = %q, Length = %s, Looped = %s, Speed = %s, TimePosition = %s, On = %q },",
			r.who, tostring(r.id), fn(r.first, 3), fn(r.last - (rec.t0 or Rec.t0 or 0), 3), r.prio, fn(r.len, 3), tostring(r.looped), fn(r.speed, 2), fn(r.tp, 3), r.host))
	end
	a("\t},")
	a("\tPeakSpeed = " .. fn(rec.peak or 0, 3) .. ",")
	do
		local ok, err = pcall(X.comboOut, rec, a, tm)
		if not ok then a("\t-- (Combo couldn't be written: " .. tostring(err) .. ")") end
	end
	local function tag(ev, s)
		return rec.startup and (string.gsub(s, "^{ ", "{ Phase = " .. qs(ev.phase or "hit") .. ", ", 1)) or s
	end
	local function list(title, pred, f)
		a("\t" .. title .. " = {")
		for _, ev in pairs(rec.events) do if pred(ev) then a("\t\t" .. tag(ev, f(ev)) .. ",") end end
		a("\t},")
	end
	list("Animations", function(e) return e.cat == "ANIM" and e.who == "YOU" and not e.data.kind end, function(e)
		local mk = {}
		for _, m in pairs(e.data.markers or {}) do mk[#mk + 1] = string.format("{ Name = %s, Time = %s }", qs(m.name), fn(m.time, 3)) end
		return string.format("{ At = %s, Id = \"rbxassetid://%s\", Name = %s, Priority = %q, Speed = %s, Length = %s, Played = %s%s }", tm(e.rt), e.data.id, qs(e.data.name),
			e.data.priority, fn(e.data.speed, 3), fn(e.data.length or 0, 3), fn(e.data.played or 0, 3), #mk > 0 and (", Markers = { " .. table.concat(mk, ", ") .. " }") or "")
	end)
	list("AnimationEvents", function(e) return (e.cat == "MARKER" or (e.cat == "ANIM" and e.data.kind)) and (e.who == "YOU" or e.data.kind == "speed" or e.data.kind == "timejump") end, function(e)
		local extra = ""
		if e.data.kind == "speed" or e.data.kind == "timejump" then
			-- (3.2: the speed it went from / to, and whose animation)
			extra = string.format(", From = %s, To = %s, Who = %s", fn(e.data.from or 0, 3), fn(e.data.to or 0, 3), qs(e.who or "?"))
		end
		return string.format("{ At = %s, Kind = %q, Name = %s, AnimTime = %s, Param = %s%s }", tm(e.rt), e.data.kind or "marker", qs(e.data.name or e.data.id or "?"), fn(e.data.at or 0, 3), qs(e.data.param or ""), extra)
	end)
	a("\tVelocity = {")
	local stp = math.max(1, math.floor(math.max(#rec.path, 1) / 250))
	for i = 1, #rec.path, stp do
		local p = rec.path[i]
		if p.vel then a(string.format("\t\t{ At = %s, LocalVelocity = %s, Speed = %s },", tm(p.t), v3l(p.vel), fn(p.speed or 0, 2))) end
	end
	a("\t},")
	a("\tVelocityPhases = {")
	for _, ph in pairs(phases(rec.path)) do
		a(string.format("\t\t{ From = %s, To = %s, LocalVelocity = %s, PeakSpeed = %s },", tm(ph.from), tm(ph.to), v3l(ph.dir), fn(ph.peak, 2)))
	end
	a("\t},")
	-- (3.23) the sounds on them: their hit sounds
	list("VictimSounds", function(e) return e.cat == "SOUND" and e.victim and not e.data.qte end, function(e)
		local dd = e.data
		return string.format("{ At = %s, Who = %s, Id = \"rbxassetid://%s\", Name = %s, Volume = %s, PlaybackSpeed = %s, TimePosition = %s, Parent = %s, Duration = %s, RollOffMode = %q%s }",
			tm(e.rt), qs(tostring(e.who)), dd.id, qs(dd.name), fn(dd.volume, 3), fn(dd.speed, 3), fn(dd.startAt or dd.timePosition, 3), qs(dd.parent), fn(dd.played or dd.length or 0, 3),
			dd.rollOffMode or "Inverse", (dd.rollOffMin and (", RollOffMin = " .. fn(dd.rollOffMin, 1) .. ", RollOffMax = " .. fn(dd.rollOffMax or 0, 1)) or ""))
	end)
	list("Sounds", function(e) return e.cat == "SOUND" and not e.victim and not e.data.qte end, function(e)
		local dd = e.data
		return string.format("{ At = %s, Id = \"rbxassetid://%s\", Name = %s, Volume = %s, PlaybackSpeed = %s, TimePosition = %s, Parent = %s, Duration = %s, RollOffMode = %q%s }",
			tm(e.rt), dd.id, qs(dd.name), fn(dd.volume, 3), fn(dd.speed, 3), fn(dd.startAt or dd.timePosition, 3), qs(dd.parent), fn(dd.played or dd.length or 0, 3), dd.rollOffMode or "Inverse",
			-- (3.4: the volume heard (after the player's own setting), whether it had no position (flat - heard at full
			-- volume anywhere), and how far it carries)
			(dd.playedVolume and dd.playedVolume ~= dd.volume and (", PlayedVolume = " .. fn(dd.playedVolume, 3)) or "") ..
			(dd.flat and ", Flat = true" or "") ..
			(dd.region and (", PlaybackRegion = { " .. fn(dd.region[1], 3) .. ", " .. fn(dd.region[2], 3) .. " }") or "") ..
			(dd.foundPlaying and ", FoundPlaying = true" or "") ..
			(dd.seeks and #dd.seeks > 0 and (", Seeks = { " .. (function()
				local o = {}
				for _, x in pairs(dd.seeks) do o[#o + 1] = "{ " .. fn(x[1], 3) .. ", " .. fn(x[2], 3) .. " }" end
				return table.concat(o, ", ")
			end)() .. " }") or "") ..
			(dd.rollOffMin and (", RollOffMin = " .. fn(dd.rollOffMin, 1) .. ", RollOffMax = " .. fn(dd.rollOffMax or 0, 1)) or "") ..
			(dd.setting and (", VolumeSetting = { " .. qs(dd.setting[1]) .. ", " .. fn(dd.setting[2], 3) .. " }") or ""))
	end)
	list("Effects", function(e) return e.cat == "VFX" and not e.data.kind end, function(e)
		local d = e.data
		local as, co = {}, {}
		for _, x in pairs(d.assets or {}) do as[#as + 1] = string.format("{ Property = %s, Id = %s, Raw = %s }", qs(x.property), qs(x.id or ""), qs(x.raw)) end
		for _, x in pairs(d.colors or {}) do co[#co + 1] = string.format("{ Property = %s, Hex = %s }", qs(x.property), qs(x.hex)) end
		local mo = {}
		local ms = d.motion or {}
		local step = math.max(1, math.floor(#ms / 40))
		for k = 1, #ms, step do
			local x = ms[k]
			mo[#mo + 1] = string.format("{ T = %s%s%s%s%s%s%s }", fn(x.t, 3), x.pos and (", Offset = " .. v3l(x.pos)) or "", x.rot and (", Rot = " .. v3l(x.rot)) or "", x.size and (", Size = " .. v3l(x.size)) or "",
				x.transparency and (", Transparency = " .. fn(x.transparency, 3)) or "", x.scale and (", MeshScale = " .. v3l(x.scale)) or "", x.decal and (", DecalTransparency = " .. fn(x.decal, 3)) or "")
		end
		if #ms > 1 and (#ms - 1) % step ~= 0 then
			local x = ms[#ms]
			mo[#mo + 1] = string.format("{ T = %s%s%s%s%s%s%s }", fn(x.t, 3), x.pos and (", Offset = " .. v3l(x.pos)) or "", x.rot and (", Rot = " .. v3l(x.rot)) or "", x.size and (", Size = " .. v3l(x.size)) or "",
				x.transparency and (", Transparency = " .. fn(x.transparency, 3)) or "", x.scale and (", MeshScale = " .. v3l(x.scale)) or "", x.decal and (", DecalTransparency = " .. fn(x.decal, 3)) or "")
		end
		local at = {}
		for k, x in pairs(d.attributes or {}) do at[#at + 1] = string.format("[%s] = %s", qs(k), type(x) == "string" and qs(x) or tostring(x)) end
		local mm = {}
		for _, x in pairs(d.meshes or {}) do mm[#mm + 1] = mLua(x) end
		return string.format("{ At = %s, Name = %s, Class = %q, Folder = %s, Offset = %s, HostSize = %s, HostTexture = %s, HostMeshId = %s, Lifetime = %s, EmitterCount = %d, BeamCount = %d, TrailCount = %d, Assets = { %s }, Colors = { %s }%s%s%s%s%s }",
			tm(e.rt), qs(d.name), d.class, qs(d.folder or "?"), d.offsetCF and cfl(d.offsetCF) or "CFrame.new()", d.size and v3l(d.size) or "Vector3.one",
			qs(d.hostTexture or ""), qs(d.hostMeshId or ""), fn(d.lifetime or 0, 3), #(d.emitters or {}), #(d.beams or {}), #(d.trails or {}), table.concat(as, ", "), table.concat(co, ", "),
			d.saved and (", Saved = " .. qs(d.saved)) or "", d.weldedTo and (", WeldedTo = " .. qs(d.weldedTo)) or "",
			#at > 0 and (", Attributes = { " .. table.concat(at, ", ") .. " }") or "", #mo > 0 and (", Motion = { " .. table.concat(mo, ", ") .. " }") or "", #mm > 0 and (", Meshes = { " .. table.concat(mm, ", ") .. " }") or "")
			:sub(1, -3) .. (d.camCF and (", FromCamera = " .. cfl(d.camCF)) or "") .. (function()
				local lp = X.loopList(d, Rec.t0)
				return #lp > 0 and (", Loops = { " .. table.concat(lp, ", ") .. " }") or ""
			end)() .. X.effExtra(d) .. " }"
	end)
	-- (3.3) what kept going: effects whose emitters stayed on, or were emitted again and again (Off = nil: still on at the end)
	a("\tLoops = {")
	for _, e in pairs(rec.events) do
		if e.cat == "VFX" and not e.data.kind and e.data.loops then
			local lp = X.loopList(e.data, Rec.t0)
			if #lp > 0 then a(string.format("\t\t{ At = %s, Name = %s, Folder = %s, Emitters = { %s } },", fn(math.max(e.rt or 0, 0), 3), qs(e.data.name), qs(e.data.folder or "?"), table.concat(lp, ", "))) end
		end
	end
	a("\t},")
	-- (3.2) projectiles: effects that travelled (from their own motion samples, measured from where you started)
	a("\tProjectiles = { -- From / To: from where you stood at the start (fwd = -Z); Speed studs/s; Drop: how far it fell below a straight line")
	for _, e in pairs(rec.events) do
		local ms = e.cat == "VFX" and not e.data.kind and e.data.motion
		if ms and #ms >= 2 then
			local f, l = nil, nil
			for _, x in pairs(ms) do if x.pos then f = f or x l = x end end
			if f and l and l ~= f and (l.pos - f.pos).Magnitude > 8 and l.t > f.t then
				local dt = l.t - f.t
				local mid = nil
				for _, x in pairs(ms) do if x.pos and x.t >= f.t + dt * 0.4 and x.t <= f.t + dt * 0.6 then mid = x break end end
				local drop = 0
				if mid then drop = ((f.pos + l.pos) / 2).Y - mid.pos.Y end
				a(string.format("\t\t{ At = %s, Name = %s, Class = %q, From = %s, To = %s, Direction = %s, Speed = %s, Flight = %s, Drop = %s, Lifetime = %s },",
					tm(e.rt + f.t), qs(e.data.name), e.data.class or "?", v3l(f.pos), v3l(l.pos), v3l((l.pos - f.pos).Unit), fn((l.pos - f.pos).Magnitude / dt, 2),
					fn(dt, 3), fn(-drop, 2), fn(e.data.lifetime or 0, 3)))
			end
		end
	end
	a("\t},")
	a("\tEmitterDumps = { -- identical emitters are written once (later copies say which one)")
	local ei = 0
	local dumped = {}
	local function dump1(em, v, label)
		local code = emitLua(em, v)
		local prev = dumped[code]
		if prev then a("\t\t\t-- " .. label .. " " .. tostring(em.name) .. ": same as " .. prev) return end
		dumped[code] = "#" .. ei .. " " .. tostring(em.name)
		a("\t\t\t{ -- " .. label)
		a(code)
		a("\t\t\t},")
	end
	Out.dump1 = dump1
	for _, ev in pairs(rec.events) do
		if ev.cat == "VFX" and not ev.data.kind and not ev.data.duplicate then
			ei = ei + 1
			a(string.format("\t\t[%d] = { -- %s '%s' at %ss", ei, ev.data.class, ev.data.name, tm(ev.rt)))
			for _, em in pairs(ev.data.emitters or {}) do
				dump1(em, "em", "EMITTER on part of size " .. (em.hostSize and v3l(Vector3.new(em.hostSize[1], em.hostSize[2], em.hostSize[3])) or "?"))
			end
			for _, em in pairs(ev.data.beams or {}) do dump1(em, "bm", "BEAM") end
			for _, em in pairs(ev.data.trails or {}) do dump1(em, "tr", "TRAIL") end
			a("\t\t},")
		end
	end
	a("\t},")
	list("EffectCalls", function(e) return e.cat == "EFFECT" end, function(e)
		-- (3.17: Via = "local" (the game ran it here) / "server"; Full = every argument written out in full)
		return string.format("{ At = %s, Who = %s, Module = %s, Func = %s, Assets = %s, Args = %s%s%s%s }", tm(e.rt), qs(e.who), qs(e.data.module), qs(e.data.func),
			qs(e.data.assets or ""), qs(ser(e.data.args)), e.data.saved and (", Saved = " .. qs(e.data.saved)) or "", e.data.via and (", Via = " .. qs(e.data.via)) or "",
			", Full = " .. (e.data.full or X.full(e.data.args or {})))
	end)
	list("Emits", function(e) return e.cat == "VFX" and e.data.kind == "emit" end, function(e)
		local l2 = {}
		for _, x in pairs(e.data.emits or {}) do l2[#l2 + 1] = string.format("{ %s, %s }", qs(x.path), fn(x.count)) end
		return string.format("{ At = %s, Root = %s, Total = %s, Emitters = { %s } }", tm(e.rt), qs(e.data.root), fn(e.data.total), table.concat(l2, ", "))
	end)
	list("Tweens", function(e) return e.cat == "TWEEN" or (e.cat == "SCREEN" and e.data.kind == "tween") end, function(e)
		local d = e.data
		return string.format("{ At = %s, Target = %s, Class = %q, Info = TweenInfo.new(%s, Enum.EasingStyle.%s, Enum.EasingDirection.%s, %d, %s, %s), Goals = { %s } }",
			tm(e.rt), qs(d.target), d.class, fn(d.time, 4), d.style, d.dir, d.rep or 0, tostring(d.rev or false), fn(d.delay or 0, 4), table.concat(d.goals or {}, ", "))
	end)
	a("\tTemplates = {")
	do
		local seen = {}
		for _, ev in pairs(rec.events) do
			if ev.cat == "EFFECT" and ev.data.templates and not seen[ev.data.assets] then
				seen[ev.data.assets] = true
				a("\t\t[" .. qs(ev.data.assets) .. "] = { -- " .. ev.data.module .. "." .. ev.data.func)
				for _, t in pairs(ev.data.templates) do
					local d = t.d
					if t.sound then
						a(string.format("\t\t\t{ Path = %s, Class = \"Sound\", Id = \"rbxassetid://%s\", Volume = %s, PlaybackSpeed = %s },", qs(t.path), tostring(t.sound.id), fn(t.sound.volume, 3), fn(t.sound.speed, 3)))
					elseif t.anim then
						a(string.format("\t\t\t{ Path = %s, Class = \"Animation\", Id = \"rbxassetid://%s\" },", qs(t.path), tostring(t.anim)))
					elseif d then
						a(string.format("\t\t\t{ Path = %s, Class = %q, Size = %s, HostTexture = %s, HostMeshId = %s, EmitterCount = %d, BeamCount = %d, TrailCount = %d,",
							qs(t.path), t.class, d.size and v3l(d.size) or "nil", qs(d.hostTexture or ""), qs(d.hostMeshId or ""), #(d.emitters or {}), #(d.beams or {}), #(d.trails or {})))
						for _, x in pairs(d.meshes or {}) do a("\t\t\t\t" .. mLua(x) .. ", -- MESH") end
						for _, em in pairs(d.emitters or {}) do Out.dump1(em, "em", "EMITTER") end
						for _, em in pairs(d.beams or {}) do Out.dump1(em, "bm", "BEAM") end
						for _, em in pairs(d.trails or {}) do Out.dump1(em, "tr", "TRAIL") end
						a("\t\t\t},")
					end
				end
				a("\t\t},")
			end
		end
	end
	a("\t},")
	a("\tBuilders = {")
	a(X.TREEHEADER)
	do
		local done = {}
		local function emit(key, tree)
			if not tree then return end
			local code = X.treeLua(tree, "\t\t\t")
			if done[code] then a("\t\t-- " .. key .. ": same as " .. done[code]) return end
			done[code] = key
			a(string.format("\t\t[%q] = function()\n\t\t\treturn %s\n\t\tend,", key, string.gsub(code, "^%s+", "")))
		end
		for _, e in pairs(rec.events) do
			if e.cat == "VFX" and not e.data.kind and e.data.tree then emit(string.format("%s @%s", e.data.name, tm(e.rt)), e.data.tree) end
		end
		for _, e in pairs(rec.events) do
			if e.cat == "EFFECT" and e.data.templates then
				for _, t in pairs(e.data.templates) do emit("TEMPLATE " .. t.path, t.tree) end
			end
		end
	end
	a("\t},")
	list("Hitboxes", function(e) return e.cat == "HITBOX" and e.data.kind ~= "touch" end, function(e)
		return string.format("{ At = %s, Name = %s, Kind = %q, Size = %s, Offset = %s, Duration = %s }", tm(e.rt), qs(e.data.name), e.data.kind or "add",
			e.data.size and v3l(e.data.size) or "Vector3.one", e.data.offsetCF and cfl(e.data.offsetCF) or "CFrame.new()", fn(e.data.lifetime or 0.1, 3))
	end)
	list("HitboxTouches", function(e) return e.cat == "HITBOX" and e.data.kind == "touch" end, function(e)
		return string.format("{ At = %s, Hitbox = %s, Touched = %s, Victim = %s, Offset = %s, Distance = %s }", tm(e.rt), qs(e.data.name), qs(e.data.touched),
			qs(e.data.victim or ""), e.data.offsetCF and cfl(e.data.offsetCF) or "CFrame.new()", fn(e.data.distance or 0, 2))
	end)
	a("\tInferredHitboxes = {")
	for _, h in pairs(infer(rec)) do
		a(string.format("\t\t{ At = %s, Offset = CFrame.new(%s, %s, %s), Size = %s, Hits = %d, Damage = %s },", tm(h.at), fn(h.offset.X), fn(h.offset.Y), fn(h.offset.Z), v3l(h.size), h.hits, fn(h.damage, 2)))
	end
	a("\t},")
	list("Movement", function(e) return e.cat == "MOVE" and e.who == "YOU" and e.data.kind ~= "end" end, function(e)
		return string.format("{ At = %s, Class = %q%s%s }", tm(e.rt), e.data.class or "?", e.data.localVelocity and (", LocalVelocity = " .. v3l(e.data.localVelocity)) or "",
			e.data.duration and (", Duration = " .. fn(e.data.duration, 3)) or "")
	end)
	a("\tDamage = {")
	for _, e in Out.hits(rec, function(e) return e.who ~= "YOU" end) do
		a(string.format("\t\t{ At = %s, Target = %s, Amount = %s },", tm(e.rt), qs(e.data.target), fn(e.data.amount, 2)))
	end
	a("\t},")
	a("\tVictim = {")
	for n, i in pairs(rec.vinfo or {}) do
		a("\t\t[" .. qs(n) .. "] = {")
		a(string.format("\t\t\tFirstAt = %s, MinDistance = %s, PeakSpeed = %s, Health = %s, MaxHealth = %s, TrackedBy = %s,", fn(i.firstAt or 0, 3), fn(i.minDist or 0, 2),
			fn(i.peak or 0, 2), fn(i.hp or 0, 1), fn(i.maxhp or 0, 1), qs(table.concat(i.reasons or {}, "+"))))
		a("\t\t\tTrack = {")
		local tr = i.track or {}
		-- (another character's movement reaches this screen late: one-way ping + Roblox's ~0.1s smoothing buffer)
		local plag = rec.net and (rec.net.ping / 2000 + 0.1) or 0.15
		a(string.format("\t\t\tPhysicsLag = %s, -- their movement below is seen ~this late: real time ≈ At - PhysicsLag (ServerAt)", fn(plag, 3)))
		local ts = math.max(1, math.floor(math.max(#tr, 1) / 250))
		for x = 1, #tr, ts do
			local p = tr[x]
			a(string.format("\t\t\t\t{ At = %s, ServerAt = %s, FromYou = %s, Yaw = %s, Distance = %s, FromStart = %s, LocalVelocity = %s, Speed = %s%s },", tm(p.t), tm(math.max(0, p.t - plag)),
				p.rel and v3l(p.rel) or "nil", fn(p.yaw or 0, 1), fn(p.dist or 0, 2), v3l(p.pos), p.vel and v3l(p.vel) or "Vector3.zero", fn(p.speed or 0, 2),
				p.cf and (", World = " .. X.full(p.cf)) or ""))
		end
		a("\t\t\t},")
		a("\t\t\tHolds = { -- spans they stayed put relative to you: Hold = CFrame from your root (grab offset), Carried = studs moved together")
		for _, h in pairs(X.holds(tr)) do
			a(string.format("\t\t\t\t{ From = %s, To = %s, Hold = CFrame.new(%s, %s, %s) * CFrame.Angles(0, math.rad(%s), 0), Distance = %s, Carried = %s },", tm(h.from), tm(h.to),
				fn(h.rel.X, 2), fn(h.rel.Y, 2), fn(h.rel.Z, 2), fn(h.yaw or 0, 0), fn(h.dist or 0, 2), fn(h.carried, 2)))
		end
		a("\t\t\t},")
		a("\t\t},")
	end
	local function vlist(title, pred, f)
		a("\t\t" .. title .. " = {")
		for _, ev in pairs(rec.events) do if ev.victim and pred(ev) then a("\t\t\t" .. tag(ev, f(ev)) .. ",") end end
		a("\t\t},")
	end
	vlist("Animations", function(e) return e.cat == "ANIM" and not e.data.kind end, function(e)
		return string.format("{ At = %s, Who = %s, Id = \"rbxassetid://%s\", Name = %s, Speed = %s, Played = %s }", tm(e.rt), qs(e.who), e.data.id, qs(e.data.name), fn(e.data.speed, 3), fn(e.data.played or 0, 3))
	end)
	vlist("Knockback", function(e) return (e.cat == "MOVE" and e.data.kind ~= "end") or (e.cat == "VELOCITY" and e.data.localVelocity) end, function(e)
		return string.format("{ At = %s, Who = %s, LocalVelocity = %s, Speed = %s }", tm(e.rt), qs(e.who),
			e.data.localVelocity and v3l(e.data.localVelocity) or "Vector3.zero", fn(e.data.speed or 0, 2))
	end)
	vlist("Markers", function(e) return e.cat == "STATE" and e.data.kind == "childAdded" end, function(e)
		return string.format("{ At = %s, Who = %s, Class = %q, Name = %s }", tm(e.rt), qs(e.who), e.data.class, qs(e.data.name))
	end)
	a("\t},")
	list("Camera", function(e) return e.cat == "CAMERA" end, function(e)
		if e.data.kind == "fov" then
			return string.format("{ At = %s, Kind = \"FOV\", From = %s, Peak = %s, To = %s, Duration = %s }", tm(e.rt), fn(e.data.from, 2), fn(e.data.peak, 2), fn(e.data.to, 2), fn(e.data.duration, 3))
		end
		if e.data.kind == "type" then
			return string.format("{ At = %s, Kind = \"CameraType\", From = %q, To = %q }", tm(e.rt), e.data.from, e.data.to)
		end
		if e.data.kind == "cutscene" then
			local fr = {}
			for i, f in pairs(e.data.frames) do
				fr[i] = "{ " .. fn(f[1], 3) .. ", " .. fn(f[2], 2) .. ", " .. fn(f[3], 2) .. ", " .. fn(f[4], 2) .. ", " .. fn(f[5], 2) .. ", " .. fn(f[6], 2) .. ", " .. fn(f[7], 2) .. ", " .. fn(f[8], 2) .. " }"
			end
			return string.format("{ At = %s, Kind = \"Cutscene\", Duration = %s, CameraType = %q, Subject = %s, FovBefore = %s, FovAfter = %s, -- Frames: { time, x, y, z (studs from your root, local), rx, ry, rz (deg, YXZ), fov } - camera = root.CFrame * CFrame.new(x, y, z) * CFrame.fromEulerAnglesYXZ(rad(rx), rad(ry), rad(rz))\n\t\t\tFrames = { %s } }",
				tm(e.rt), fn(e.data.duration, 3), e.data.ctype or "?", qs(e.data.subject or "?"), fn(e.data.fovFrom or 0, 2), fn(e.data.fovTo or 0, 2), table.concat(fr, ", "))
		end
		if e.data.kind == "mauio" then
			local s = e.data.s or {}
			local am = s.AxisMultipliers
			return string.format("{ At = %s, Kind = \"MauioShake\", Length = %s, Intensity = %s, TweenSpeed = %s, AxisMultipliers = %s, FadeStyle = %q, PositionStyle = %q, TSFalloffPercent = %s, EndIntensity = %s }",
				tm(e.rt), fn(tonumber(s.Length) or 0, 4), fn(tonumber(s.Intensity) or 0, 4), fn(tonumber(s.TweenSpeed) or 0, 4),
				typeof(am) == "Vector3" and v3l(am) or "nil", tostring(s.FadeStyle), tostring(s.PositionStyle), fn(tonumber(s.TSFalloffPercent) or 1, 4), fn(tonumber(s.EndIntensity) or 0, 4))
		end
		return string.format("{ At = %s, Kind = \"Shake\", Duration = %s, Strength = %s, Source = %q }", tm(e.rt), fn(e.data.duration or 0, 3), fn(e.data.strength or 0, 3), e.data.source or "camera (degrees)")
	end)
	list("Screen", function(e) return e.cat == "SCREEN" end, function(e)
		return string.format("{ At = %s, Kind = %q, Class = %q, Name = %s, Detail = %s%s }", tm(e.rt), e.data.kind or "?", e.data.class or "?", qs(e.data.name or "?"),
			qs(e.text or ""), e.data.images and #e.data.images > 0 and (", Images = { " .. table.concat((function() local o = {} for _, x in pairs(e.data.images) do o[#o + 1] = qs(x) end return o end)(), ", ") .. " }") or "")
	end)
	a("\tRemotes = {")
	for _, g2 in pairs(Out.remotes(rec)) do
		local e = g2.ev
		a(string.format("\t\t{ At = %s, Remote = %s, Label = %s, Args = %s%s },", tm(e.rt), qs(e.data.remote), qs(e.data.label or ""), qs(ser(e.data.args)),
			g2.n > 1 and string.format(", Count = %d, Until = %s", g2.n, tm(g2.lastT)) or ""))
	end
	a("\t},")
	a("\tAnimRelative = { -- per animation of yours: what happened, in seconds after it started (lag-free gaps)")
	for _, R in pairs(Out.relative(rec)) do
		if #R.events > 0 then
			a(string.format("\t\t{ Anim = \"rbxassetid://%s\", Name = %s, Start = %s, Played = %s, Events = {", R.anim.data.id, qs(R.anim.data.name), tm(R.anim.rt), fn(R.anim.data.played or 0, 3)))
			for _, e in pairs(R.events) do
				a(string.format("\t\t\t{ %s, %q, %s, %s },", fn(e.rt - R.anim.rt, 3), e.cat, qs(e.who), qs(string.sub(e.text, 1, 160))))
			end
			a("\t\t} },")
		end
	end
	a("\t},")
	X.worldOut(rec, a, tm)
	do
		local ok, err = pcall(X.wpnOut, rec, a, tm)
		if not ok then a("\t-- (Weapons couldn't be written: " .. tostring(err) .. ")") end
		ok, err = pcall(X.changesOut, rec, a, tm)
		if not ok then a("\t-- (Changes couldn't be written: " .. tostring(err) .. ")") end
	end
	if rec.precise then
		local okp, errp = pcall(X.preciseOut, rec, a, tm)
		if not okp then a("\t-- (Precise couldn't be written: " .. tostring(errp) .. ")") end
	end
	a("\tPath = { -- Offset: from where you stood at the start (fwd = -Z); World: your root's own CFrame (3.6)")
	local ps = math.max(1, math.floor(#rec.path / 250))
	for i = 1, #rec.path, ps do
		local p = rec.path[i]
		-- (3.6: around a teleport every point is kept)
		a(string.format("\t\t{ At = %s, Offset = %s, Speed = %s%s },", tm(p.t), v3l(p.pos), fn(p.speed or 0, 2), p.cf and (", World = " .. X.full(p.cf)) or ""))
		if ps > 1 then
			for k = i + 1, math.min(i + ps - 1, #rec.path) do
				local q, q0 = rec.path[k], rec.path[k - 1]
				if q.wp and q0.wp and (q.wp - q0.wp).Magnitude > 30 then
					a(string.format("\t\t{ At = %s, Offset = %s, Speed = %s%s }, -- (a jump)", tm(q0.t), v3l(q0.pos), fn(q0.speed or 0, 2), q0.cf and (", World = " .. X.full(q0.cf)) or ""))
					a(string.format("\t\t{ At = %s, Offset = %s, Speed = %s%s },", tm(q.t), v3l(q.pos), fn(q.speed or 0, 2), q.cf and (", World = " .. X.full(q.cf)) or ""))
				end
			end
		end
	end
	a("\t},")
	a("}")
	return table.concat(L, "\n")
end

local PRELUDE = [==[
local Debris = game:GetService("Debris")
local REP = game:GetService("ReplicatedStorage")
local FX = REP:FindFirstChild("MoveEffects")
local Move = {}

local function playAnim(h, id, sp)
	local an = h:FindFirstChildOfClass("Animator") or h
	local a = Instance.new("Animation")
	a.AnimationId = id
	local tr = an:LoadAnimation(a)
	tr:Play()
	if sp and sp ~= 1 then tr:AdjustSpeed(sp) end
	return tr
end

local function playSound(p, id, vol, sp, tp, life, mode)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 1
	s.PlaybackSpeed = sp or 1
	s.TimePosition = tp or 0
	if mode then pcall(function() s.RollOffMode = Enum.RollOffMode[mode] end) end
	s.Parent = p
	s:Play()
	Debris:AddItem(s, math.max(life or 0, 0.1) + 1)
end

local function spawnFX(root, name, off, life)
	local src = FX and FX:FindFirstChild(name, true)
	if not src then return end
	local fx = src:Clone()
	local cf = root.CFrame * off
	if fx:IsA("BasePart") then
		fx.CFrame, fx.Anchored, fx.CanCollide = cf, true, false
	elseif fx:IsA("Model") then
		fx:PivotTo(cf)
	elseif fx:IsA("Attachment") then
		fx.Parent = workspace.Terrain
		fx.WorldCFrame = cf
	end
	if not fx.Parent then fx.Parent = workspace:FindFirstChild("Thrown") or workspace end
	for _, d in pairs(fx:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			local n, dl = d:GetAttribute("EmitCount"), d:GetAttribute("EmitDelay") or 0
			if n then task.delay(dl, function() d:Emit(n) end) end
		end
	end
	Debris:AddItem(fx, math.max(life or 1, 0.2) + 1)
end

local function addVel(root, lv, dur, force, space)
	local at = Instance.new("Attachment")
	at.Parent = root
	local x = Instance.new("LinearVelocity")
	x.Attachment0 = at
	x.RelativeTo = Enum.ActuatorRelativeTo.World
	x.VectorVelocity = (space or root.CFrame):VectorToWorldSpace(lv)
	x.MaxForce = force or 1e6
	x.Parent = root
	Debris:AddItem(x, dur)
	Debris:AddItem(at, dur)
end

local function hitbox(char, root, off, size, dur, onHit)
	local par = OverlapParams.new()
	par.FilterType = Enum.RaycastFilterType.Exclude
	par.FilterDescendantsInstances = { char }
	local hit, stop = {}, os.clock() + dur
	repeat
		for _, p in workspace:GetPartBoundsInBox(root.CFrame * off, size, par) do
			local m = p:FindFirstAncestorOfClass("Model")
			local h = m and m:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and not hit[m] then
				hit[m] = true
				task.spawn(onHit, m, h)
			end
		end
		task.wait()
	until os.clock() >= stop
end
]==]

function Out.replay(rec)
	local L = {}
	local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
	local function tm(t) return fn(math.max(t, 0), 3) end
	a("--[[")
	a("\tMove #" .. rec.index .. " · " .. rec.name .. " · " .. rec.when)
	if rec.startup then a("\tADVANCED: startup 0–" .. tm(rec.startup) .. "s, hit at " .. tm(rec.startup) .. "s") end
	a("\tClones: copy " .. (rec.save or "ReplicatedStorage.MoveLogger_Logged.<rec>") .. " into ReplicatedStorage.MoveEffects")
	a("\tUse: require(this).Play(character) — server")
	a("--]]")
	a(PRELUDE)
	a("")
	local firstHit
	for _, ev in pairs(rec.events) do
		if ev.cat == "HIT" and ev.who ~= "YOU" and (ev.data.amount or 0) > 0 then firstHit = ev.rt break end
	end
	a("local function react(aroot, vic, h, dmg)")
	a("\th:TakeDamage(dmg)")
	a("\tlocal vr = vic:FindFirstChild(\"HumanoidRootPart\")")
	if firstHit then
		local vn
		for _, ev in pairs(rec.events) do if ev.cat == "HIT" and ev.who ~= "YOU" and ev.rt == firstHit then vn = ev.who break end end
		for _, ev in pairs(rec.events) do
			if ev.victim and ev.who == vn and ev.rt >= firstHit - 0.05 then
				local dt = tm(ev.rt - firstHit)
				if ev.cat == "ANIM" and not ev.data.kind then
					a(string.format("\ttask.delay(%s, playAnim, h, \"rbxassetid://%s\", %s) -- %s", dt, ev.data.id, fn(ev.data.speed, 3), ev.data.name))
				elseif (ev.cat == "MOVE" and ev.data.localVelocity and ev.data.kind ~= "end") or (ev.cat == "VELOCITY" and ev.data.localVelocity) then
					a(string.format("\ttask.delay(%s, function() if vr then addVel(vr, %s, %s, nil, aroot.CFrame) end end) -- knockback", dt, v3l(ev.data.localVelocity), fn(ev.data.duration or 0.2, 3)))
				end
			end
		end
	else
		a("\t-- no hits recorded")
	end
	a("end")
	a("")
	a("function Move.Play(character)")
	a("\tlocal h = character:FindFirstChildOfClass(\"Humanoid\")")
	a("\tlocal root = character:FindFirstChild(\"HumanoidRootPart\")")
	a("\tif not h or not root then return end")
	if rec.startSpd and rec.startSpd > 1 then a("\taddVel(root, " .. v3l(rec.startVel) .. ", 0.05, nil, root.CFrame) -- launch") end
	local hbs = {}
	for _, ev in pairs(rec.events) do
		if ev.cat == "HITBOX" and ev.data.kind ~= "touch" then hbs[#hbs + 1] = { at = ev.rt, off = ev.data.offsetCF, size = ev.data.size, dur = ev.data.lifetime or 0.1 } end
	end
	local inf = infer(rec)
	if #hbs == 0 then
		for _, x in pairs(inf) do hbs[#hbs + 1] = { at = x.at - 0.03, off = CFrame.new(x.offset), size = x.size, dur = 0.1, dmg = x.damage / math.max(x.hits, 1) } end
	end
	local dd = #inf > 0 and (inf[1].damage / math.max(inf[1].hits, 1)) or 10
	local lines = {}
	for _, ev in pairs(rec.events) do
		local t = ev.rt
		if ev.who == "YOU" and ev.cat == "ANIM" and not ev.data.kind then
			lines[#lines + 1] = { t, string.format("task.delay(%s, playAnim, h, \"rbxassetid://%s\", %s) -- %s%s", tm(t), ev.data.id, fn(ev.data.speed, 3), ev.data.name,
				ev.phase == "startup" and " [startup]" or "") }
		elseif ev.cat == "SOUND" and not ev.victim then
			lines[#lines + 1] = { t, string.format("task.delay(%s, playSound, root, \"rbxassetid://%s\", %s, %s, %s, %s, %s) -- %s", tm(t), ev.data.id,
				fn(ev.data.volume, 3), fn(ev.data.speed, 3), fn(ev.data.startAt or ev.data.timePosition, 3), fn(ev.data.played or ev.data.length or 1, 3), qs(ev.data.rollOffMode or "Inverse"), ev.data.name) }
		elseif ev.cat == "VFX" and not ev.data.kind then
			lines[#lines + 1] = { t, string.format("task.delay(%s, spawnFX, root, %s, %s, %s) -- %s", tm(t), qs(ev.data.saved or ev.data.name),
				ev.data.offsetCF and cfl(ev.data.offsetCF) or "CFrame.new()", fn(ev.data.lifetime or 1, 3), ev.data.class) }
		elseif ev.who == "YOU" and ev.cat == "MOVE" and ev.data.localVelocity and ev.data.kind ~= "end" then
			lines[#lines + 1] = { t, string.format("task.delay(%s, addVel, root, %s, %s) -- %s", tm(t), v3l(ev.data.localVelocity), fn(ev.data.duration or 0.15, 3), ev.data.class or "impulse") }
		elseif ev.who == "YOU" and ev.cat == "VELOCITY" and ev.data.kind == "velocityPhase" and ev.data.localVelocity then
			lines[#lines + 1] = { t, string.format("task.delay(%s, addVel, root, %s, %s) -- motion phase", tm(t), v3l(ev.data.localVelocity), fn(ev.data.duration or 0.2, 3)) }
		end
	end
	for _, x in pairs(hbs) do
		lines[#lines + 1] = { x.at, string.format("task.delay(%s, function() hitbox(character, root, %s, %s, %s, function(v, hh) react(root, v, hh, %s) end) end) -- hitbox", tm(x.at),
			x.off and cfl(x.off) or "CFrame.new(0, 0, -4)", x.size and v3l(x.size) or "Vector3.new(5, 5, 5)", fn(math.max(x.dur, 0.05), 3), fn(x.dmg or dd, 2)) }
	end
	table.sort(lines, function(p, q) return p[1] < q[1] end)
	for _, l in pairs(lines) do a("\t" .. l[2]) end
	a("end")
	a("")
	a("return Move")
	return table.concat(L, "\n")
end

-- (3.13) just the combat part of a recording: your tracks, Combo / Dashes / Inputs, Weapons, your sounds
function Out.combat(rec)
	local L = {}
	local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
	local function tm(t) return fn(math.max(t, 0), 3) end
	a("-- Combat log · " .. tostring(rec.label or rec.name) .. " · " .. tostring(rec.when) .. " · times from the start (fwd = -Z)")
	a("return {")
	a(string.format("\tLabel = %s, Mode = %q, Hit = %s, Duration = %s%s,", qs(rec.label or rec.name), rec.focus and rec.focus.kind or "", tostring(rec.focus and rec.focus.hit or false),
		tm(rec.duration), rec.net and (", PingMs = " .. fn(rec.net.ping, 1)) or ""))
	a("\tYourTracks = {")
	for _, r in pairs(rec.allTracks or {}) do
		if r.who == "YOU" then
			a(string.format("\t\t{ Id = \"rbxassetid://%s\", FirstAt = %s, LastAt = %s, Priority = %q, Length = %s, Looped = %s, Speed = %s },", tostring(r.id), fn(r.first, 3),
				fn(r.last - (rec.t0 or Rec.t0 or 0), 3), r.prio, fn(r.len, 3), tostring(r.looped), fn(r.speed, 2)))
		end
	end
	a("\t},")
	local ok, err = pcall(X.comboOut, rec, a, tm)
	if not ok then a("\t-- (Combo: " .. tostring(err) .. ")") end
	a("\tSounds = {")
	for _, e in pairs(rec.events) do
		if e.cat == "SOUND" and not e.victim then
			a(string.format("\t\t{ At = %s, Id = \"rbxassetid://%s\", Name = %s, Volume = %s, Parent = %s },", tm(e.rt), tostring(e.data.id), qs(e.data.name), fn(e.data.volume or 0, 2), qs(e.data.parent or "")))
		end
	end
	a("\t},")
	a("\tDamage = {")
	for _, e in pairs(rec.events) do
		if e.cat == "HIT" then a(string.format("\t\t{ At = %s, Target = %s, Amount = %s },", tm(e.rt), qs(e.data.target or e.who), fn(e.data.amount or 0, 2))) end
	end
	a("\t},")
	ok, err = pcall(X.wpnOut, rec, a, tm)
	if not ok then a("\t-- (Weapons: " .. tostring(err) .. ")") end
	a("}")
	return table.concat(L, "\n")
end

function Out.json(rec)
	local evs = {}
	for _, ev in pairs(rec.events) do
		evs[#evs + 1] = { t = rd(ev.rt, 4), cat = ev.cat, who = ev.who, victim = ev.victim or nil, phase = ev.phase, text = ev.text, data = plain(ev.data) }
	end
	local ok, s = pcall(HS.JSONEncode, HS, { index = rec.index, name = rec.name, duration = rd(rec.duration, 4), startupDuration = rec.startup,
		when = rec.when, placeId = rec.placeId, character = rec.character, victims = rec.victims, victimInfo = plain(rec.vinfo),
		events = evs, inferredHitboxes = plain(infer(rec)), path = plain(rec.path) })
	return ok and s or ("JSON failed: " .. tostring(s))
end

---------------------------------------------------------------------------------------------------
-- (UI + startup live in their own function: keeps the main chunk under the 200-register limit of unoptimized compilers like loadstring)
---------------------------------------------------------------------------------------------------
-- (3.17) UI recorder: the UI that pops up (added to your PlayerGui, or shown), how it's built, everything done to it
-- after (frame by frame), tweens, ViewportFrames (camera / models / animations), sounds, button presses
---------------------------------------------------------------------------------------------------
X.ui = { on = false, hist = {}, n = 0 }
X.UISKIP = { AbsolutePosition = true, AbsoluteSize = true, AbsoluteRotation = true, AbsoluteCanvasSize = true, AbsoluteContentSize = true,
	AbsoluteWindowSize = true, TextBounds = true, TextFits = true, GuiState = true, ContentText = true, IsLoaded = true, Parent = true, Name = true,
	Archivable = true, CursorPosition = true, SelectionStart = true, AbsoluteCellSize = true, AbsoluteCellCount = true, CurrentPage = false,
	PlaybackLoudness = true, TimePosition = true, IsPlaying = true, TimeLength = true, Transform = true, ViewportSize = true, NearPlaneZ = true }
function X.uiMine(i) return mine(i) end
function X.uiPath(i)
	local o, n = {}, i
	while n and n ~= PG and n ~= game do table.insert(o, 1, n.Name) n = n.Parent end
	return table.concat(o, ".")
end
function X.uiLog(kind, inst, text, data)
	local U = X.ui
	if not U.on then return end
	if #U.ev >= 20000 then return end
	local e = { t = os.clock() - U.t0, kind = kind, path = typeof(inst) == "Instance" and X.uiPath(inst) or tostring(inst), text = text, data = data }
	U.ev[#U.ev + 1] = e
	if UI.uiFeed then pcall(UI.uiFeed, e) end
	return e
end
local function uiVal(root, i, k)
	local v = gp(i, k)
	local t = typeof(v)
	if t == "Instance" then
		if v == root or v:IsDescendantOf(root) then
			local o, x = {}, v
			while x and x ~= root do table.insert(o, 1, x.Name) x = x.Parent end
			return { ref = "." .. table.concat(o, ".") }
		end
		return { ref = "<outside> " .. sp(v, 4) }
	end
	if t == "function" or t == "table" or t == "thread" or t == "RBXScriptSignal" then return nil end
	return v
end
-- every change made to one popup (it and everything in it), each property at most ChangeHz times a second, its last value always
function X.uiWatch(P)
	local U = X.ui
	local root = P.inst
	local cs, lastT, pend, n = {}, {}, {}, 0
	P.changes = {}
	local function rel(i)
		if i == root then return "." end
		local o, x = {}, i
		while x and x ~= root do table.insert(o, 1, x.Name) x = x.Parent end
		return table.concat(o, ".")
	end
	local function put1(i, k, v)
		if not U.on or U.nchg >= C.UIMaxChanges then return end
		U.nchg = U.nchg + 1
		P.changes[#P.changes + 1] = { rd(os.clock() - P.born, 3), rel(i), k, v }
	end
	local function one(i, k)
		if X.UISKIP[k] then return end
		local ik = lastT[i]
		if not ik then ik = {} lastT[i] = ik end
		local t = os.clock()
		local step = 1 / math.max(C.ChangeHz, 1)
		if ik[k] and t - ik[k] < step then
			pend[i] = pend[i] or {}
			if not pend[i][k] then
				pend[i][k] = true
				X.later(step, function()
					if pend[i] then pend[i][k] = nil end
					ik[k] = os.clock()
					local v = uiVal(root, i, k)
					if v ~= nil then put1(i, k, v) end
				end)
			end
			return
		end
		ik[k] = t
		local v = uiVal(root, i, k)
		if v ~= nil then put1(i, k, v) end
	end
	local function watch(i)
		if n >= C.UIWatchMax or i:IsA("LuaSourceContainer") then return end
		n = n + 1
		if i:IsA("ValueBase") then
			cs[#cs + 1] = i.Changed:Connect(g(function(v) if typeof(v) ~= "Instance" then put1(i, "Value", v) end end))
		else
			cs[#cs + 1] = i.Changed:Connect(g(function(k) if type(k) == "string" then one(i, k) end end))
		end
		cs[#cs + 1] = i.AttributeChanged:Connect(g(function(k) put1(i, "@" .. k, i:GetAttribute(k)) end))
		if C.UIViewports and i:IsA("Animator") then pcall(X.uiAnimator, P, i) end
		if C.UIViewports and i:IsA("ViewportFrame") then pcall(X.uiViewport, P, i) end
	end
	watch(root)
	for _, x in ipairs(root:GetDescendants()) do watch(x) end
	cs[#cs + 1] = root.DescendantAdded:Connect(g(function(x)
		local tree = sf(X.snap, x, { n = C.TreeNodes - 200 })
		put1(x, "+", { added = x.ClassName, tree = tree })
		watch(x)
	end))
	cs[#cs + 1] = root.DescendantRemoving:Connect(g(function(x) put1(x, "-", { removed = x.ClassName }) end))
	cs[#cs + 1] = root.AncestryChanged:Connect(g(function(_, p)
		if p == nil and not P.gone then
			P.gone = os.clock() - U.t0
			X.uiLog("removed", root, "removed after " .. fn(os.clock() - P.born, 2) .. "s", nil)
		end
	end))
	P.stop = function() for _, c in pairs(cs) do pcall(function() c:Disconnect() end) end end
	U.stops[#U.stops + 1] = P.stop
end
-- a ViewportFrame: its camera, what's in it (in the builder), and its camera moving
function X.uiViewport(P, vf)
	local U = X.ui
	if U.vfSeen[vf] then return end
	U.vfSeen[vf] = true
	local cam = gp(vf, "CurrentCamera")
	local v = { path = X.uiPath(vf), at = os.clock() - U.t0, popup = P.idx, anims = {}, models = {} }
	if cam then
		v.camera = { path = cam:IsDescendantOf(vf) and ("." .. cam.Name) or sp(cam, 4), cf = gp(cam, "CFrame"), fov = gp(cam, "FieldOfView") }
		-- (a camera outside the popup is watched here too)
		if not cam:IsDescendantOf(P.inst) then
			v.camMoves = {}
			local last = 0
			U.stops[#U.stops + 1] = (function()
				local c = cam:GetPropertyChangedSignal("CFrame"):Connect(function()
					local t = os.clock()
					if t - last < 1 / math.max(C.ChangeHz, 1) or #v.camMoves >= 3000 then return end
					last = t
					v.camMoves[#v.camMoves + 1] = { rd(t - U.t0, 3), cam.CFrame, cam.FieldOfView }
				end)
				return function() c:Disconnect() end
			end)()
		end
	end
	for _, m in ipairs(vf:GetDescendants()) do
		if m:IsA("Model") and m.Parent and (m.Parent == vf or m.Parent:IsA("WorldModel")) then
			local hum = m:FindFirstChildOfClass("Humanoid")
			v.models[#v.models + 1] = { name = m.Name, rig = hum and (hum.RigType and hum.RigType.Name) or (m:FindFirstChildWhichIsA("AnimationController", true) and "AnimationController") or nil,
				pivot = sf(function() return m:GetPivot() end) }
		end
		if m:IsA("Animator") then pcall(X.uiAnimator, P, m, v) end
	end
	P.viewports = P.viewports or {}
	P.viewports[#P.viewports + 1] = v
	U.viewports[#U.viewports + 1] = v
	X.uiLog("viewport", vf, "ViewportFrame: " .. #v.models .. " model(s)" .. (v.camera and (", camera FOV " .. fn(v.camera.fov or 0, 1)) or ""), nil)
end
-- animations played on a rig in the UI (a character in a ViewportFrame...)
function X.uiAnimator(P, an, v)
	local U = X.ui
	if U.anSeen[an] then return end
	U.anSeen[an] = true
	local function one(tr, already)
		local a = tr.Animation
		local id = a and aid(a.AnimationId) or "?"
		local rig = an.Parent and an.Parent.Parent
		local r = { id = id, rig = rig and rig.Name or "?", at = os.clock() - U.t0 - (already and (tr.TimePosition / math.max(tr.Speed, 1e-3)) or 0), speed = rd(tr.Speed, 3),
			length = rd(tr.Length, 3), looped = tr.Looped, priority = tr.Priority.Name, already = already or nil }
		U.anims[#U.anims + 1] = r
		if v then v.anims[#v.anims + 1] = r end
		fetch(id)
		X.uiLog("anim", rig or an, "▶ rbxassetid://" .. id .. " on " .. r.rig .. (r.looped and " (looped)" or ""), nil)
		tr.Stopped:Once(function()
			r.played = rd(os.clock() - U.t0 - r.at, 3)
			local info = kfs[id]
			if type(info) == "table" and #info.markers > 0 then r.markers = info.markers end
		end)
	end
	local c = an.AnimationPlayed:Connect(g(function(tr) one(tr, false) end))
	U.stops[#U.stops + 1] = function() c:Disconnect() end
	for _, tr in pairs(sf(function() return an:GetPlayingAnimationTracks() end) or {}) do pcall(one, tr, true) end
end
-- a popup: something added to your PlayerGui (or shown) - its builder now, and everything done to it from here on
function X.uiPopup(i, how)
	local U = X.ui
	if not U.on or U.roots[i] or X.uiMine(i) then return end
	-- (inside one already being watched: that one's changes have it)
	local x = i.Parent
	while x and x ~= PG do
		if U.roots[x] then return end
		x = x.Parent
	end
	if not (i:IsA("GuiBase") or i:IsA("UIComponent")) then return end
	U.n = U.n + 1
	local P = { idx = U.n, inst = i, how = how, born = os.clock(), at = os.clock() - U.t0, class = i.ClassName, name = i.Name, path = X.uiPath(i) }
	U.roots[i] = P
	U.popups[#U.popups + 1] = P
	P.tree = sf(X.snap, i, { n = C.TreeNodes - C.UITreeNodes })
	local imgs, seen = {}, {}
	local all = i:GetDescendants()
	table.insert(all, 1, i)
	for _, d in ipairs(all) do
		for _, k in { "Image", "HoverImage", "PressedImage", "Texture", "TextureID", "MeshId", "SoundId", "AnimationId" } do
			local val = gp(d, k)
			local id = type(val) == "string" and aid(val)
			if id and not seen[id] then seen[id] = true imgs[#imgs + 1] = { k, id, d.Name } end
		end
	end
	P.assets = imgs
	-- (3.41) where everything in it actually sits on screen: { path in it, class, x, y, w, h, ZIndex, visible }, the screen size
	pcall(function()
		local cam = workspace.CurrentCamera
		P.screen = cam and cam.ViewportSize or nil
		P.layout = {}
		local function rel(x)
			if x == i then return "." end
			local o, n = {}, x
			while n and n ~= i do table.insert(o, 1, n.Name) n = n.Parent end
			return table.concat(o, ".")
		end
		for _, d in ipairs(all) do
			if #P.layout >= 600 then break end
			if d:IsA("GuiObject") then
				local ap, as = d.AbsolutePosition, d.AbsoluteSize
				P.layout[#P.layout + 1] = string.format("{ %q, %q, %d, %d, %d, %d, %d, %s }", rel(d), d.ClassName, ap.X, ap.Y, as.X, as.Y, d.ZIndex, tostring(d.Visible))
			end
		end
	end)
	local gb = gp(i, "AbsoluteSize")
	X.uiLog(how, i, (how == "shown" and "shown " or "+ ") .. i.ClassName .. " '" .. i.Name .. "'" .. (gb and (" " .. fn(gb.X, 0) .. "x" .. fn(gb.Y, 0) .. "px") or "") ..
		(#imgs > 0 and ("  " .. #imgs .. " asset(s)") or ""), nil)
	pcall(X.uiWatch, P)
end
function X.uiTween(inst, info, goals, t)
	local U = X.ui
	if not (typeof(inst) == "Instance" and inst:IsDescendantOf(PG)) or X.uiMine(inst) then return end
	if typeof(info) ~= "TweenInfo" or type(goals) ~= "table" then return end
	local gl = {}
	for k, v in pairs(goals) do gl[#gl + 1] = tostring(k) .. " = " .. (X.lit(v) or qs(ser(v))) end
	table.sort(gl)
	local d = { time = rd(info.Time, 4), style = info.EasingStyle.Name, dir = info.EasingDirection.Name, delay = rd(info.DelayTime, 4), rep = info.RepeatCount, rev = info.Reverses, goals = gl }
	local e = X.uiLog("tween", inst, "⤳ " .. inst.ClassName .. " " .. table.concat(gl, ", ") .. "  " .. fn(d.time, 3) .. "s " .. d.style .. " " .. d.dir, d)
	if e and t then e.t = t - U.t0 end
end
function X.uiSound(s)
	if not C.UISounds then return end
	if not (s:IsDescendantOf(PG) or s:IsDescendantOf(SND) or s.Parent == workspace or (workspace.CurrentCamera and s:IsDescendantOf(workspace.CurrentCamera))) then return end
	if X.uiMine(s) then return end
	X.uiLog("sound", s, "♪ " .. s.Name .. " rbxassetid://" .. tostring(aid(s.SoundId) or s.SoundId) .. " vol " .. fn(s.Volume, 2) .. " pitch " .. fn(s.PlaybackSpeed, 2),
		{ id = aid(s.SoundId), volume = rd(s.Volume, 3), speed = rd(s.PlaybackSpeed, 3) })
end
function X.uiStart(why)
	local U = X.ui
	if U.on then return end
	U.on, U.auto, U.t0 = true, why == "move", os.clock()
	U.ev, U.roots, U.popups, U.stops, U.viewports, U.anims, U.nchg = {}, setmetatable({}, { __mode = "k" }), {}, {}, {}, {}, 0
	U.vfSeen, U.anSeen = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
	HK.on = true
	-- (new UI: a few per frame, the top of each new piece only)
	local batch, pendB = {}, false
	local c1 = PG.DescendantAdded:Connect(function(d)
		if X.uiMine(d) then return end
		batch[d] = true
		if pendB then return end
		pendB = true
		task.defer(g(function()
			pendB = false
			local b = batch
			batch = {}
			for i in pairs(b) do
				local n, skip = i.Parent, false
				while n and n ~= PG do
					if b[n] then skip = true break end
					n = n.Parent
				end
				if not skip and i.Parent then X.uiPopup(i, "added") end
			end
		end))
	end)
	U.stops[#U.stops + 1] = function() c1:Disconnect() end
	-- (UI already there that's shown / hidden: ScreenGui.Enabled, GuiObject.Visible - hooked in the background)
	if C.UIShown then
		local watched = setmetatable({}, { __mode = "k" })
		local conns = {}
		local function hook(o)
			if watched[o] or X.uiMine(o) then return end
			local prop = (o:IsA("LayerCollector") and "Enabled") or (o:IsA("GuiObject") and "Visible") or nil
			if not prop then return end
			watched[o] = true
			conns[#conns + 1] = o:GetPropertyChangedSignal(prop):Connect(function()
				if not U.on then return end
				if o[prop] then
					X.uiPopup(o, "shown")
				else
					local P = U.roots[o]
					X.uiLog("hidden", o, "hidden (" .. prop .. " = false)" .. (P and (" after " .. fn(os.clock() - P.born, 2) .. "s") or ""), nil)
				end
			end)
		end
		X.job(function()
			X.walk(PG, function(d) if U.on then hook(d) end end)
		end)
		local c2 = PG.DescendantAdded:Connect(function(d) task.defer(function() if U.on then hook(d) end end) end)
		U.stops[#U.stops + 1] = function()
			c2:Disconnect()
			for _, c in pairs(conns) do c:Disconnect() end
		end
	end
	X.uiLog("start", "UI", "UI recording started" .. (why == "move" and " (with a move recording)" or ""), nil)
	if UI.refreshUI then pcall(UI.refreshUI) end
end
function X.uiStop(name)
	local U = X.ui
	if not U.on then return end
	U.on = false
	for _, s in pairs(U.stops) do pcall(s) end
	HK.on = Rec.state ~= "idle"
	X.ui.n = X.ui.n
	local r = { index = #U.hist + 1, name = name or ("UI " .. (#U.hist + 1)), when = os.date("%Y-%m-%d %H:%M:%S"), duration = os.clock() - U.t0,
		events = U.ev, popups = U.popups, viewports = U.viewports, anims = U.anims, changes = U.nchg, placeId = game.PlaceId, game = GAME.name }
	for _, P in pairs(r.popups) do
		P.inst = nil
		P.stop = nil
	end
	U.hist[#U.hist + 1] = r
	while #U.hist > 30 do table.remove(U.hist, 1) end
	U.popups, U.ev, U.roots = {}, {}, {}
	if UI.refreshUI then pcall(UI.refreshUI) end
	if toast then toast("UI recording #" .. r.index .. " saved (" .. #r.popups .. " popup(s))") end
	return r
end
-- one UI recording as a Luau table (paste-ready builders for each popup, then everything done to it)
function Out.ui(r)
	local L = {}
	local function a(s) L[#L + 1] = s if #L % 64 == 0 then X.breathe() end end
	local function tm(t) return fn(math.max(t or 0, 0), 3) end
	a("-- UI recording #" .. r.index .. " · " .. r.name .. " · " .. fn(r.duration, 2) .. "s · " .. r.when .. " · game " .. tostring(r.game) .. " (" .. tostring(r.placeId) .. ")")
	a("-- times: seconds from the start of the recording (Changes: from when that popup appeared). Paths: from your PlayerGui.")
	a(X.TREEHEADER)
	a("return {")
	a("\tName = " .. qs(r.name) .. ", Duration = " .. tm(r.duration) .. ",")
	a("\tTimeline = { -- { At, Kind, Path, Text }")
	for _, e in ipairs(r.events) do
		a(string.format("\t\t{ %s, %q, %s, %s },", tm(e.t), e.kind, qs(e.path), qs(e.text or "")))
	end
	a("\t},")
	a("\tPopups = {")
	for _, P in ipairs(r.popups) do
		a(string.format("\t\t{ N = %d, At = %s, How = %q, Path = %s, Class = %q, Name = %s%s,", P.idx, tm(P.at), P.how, qs(P.path), P.class, qs(P.name),
			P.gone and (", RemovedAt = " .. tm(P.gone)) or ""))
		local as = {}
		for _, x in ipairs(P.assets or {}) do as[#as + 1] = string.format("{ %q, \"rbxassetid://%s\", %s }", x[1], x[2], qs(x[3])) end
		a("\t\t\tAssets = { " .. table.concat(as, ", ") .. " },")
		if P.tree then
			a("\t\t\tBuilder = function() -- (needs the N / NS / CS / REF helpers above)")
			a("\t\t\t\treturn " .. string.gsub(X.treeLua(P.tree, "\t\t\t\t"), "^%s+", ""))
			a("\t\t\tend,")
		end
		if P.layout then
			a("\t\t\tScreen = " .. (P.screen and X.lit(P.screen) or "nil") .. ", Layout = { -- { path in it, class, x, y, w, h (pixels on screen), ZIndex, Visible }")
			for _, l in ipairs(P.layout) do a("\t\t\t\t" .. l .. ",") end
			a("\t\t\t},")
		end
		a("\t\t\tChanges = { -- { T, Path in it, Property, Value } (\"+\" / \"-\": added / removed)")
		for _, c in ipairs(P.changes or {}) do a("\t\t\t\t" .. X.chgLua(c) .. ",") end
		a("\t\t\t},")
		a("\t\t},")
	end
	a("\t},")
	a("\tTweens = { -- TweenService:Create on UI (needs the executor hook)")
	for _, e in ipairs(r.events) do
		if e.kind == "tween" and e.data then
			local d = e.data
			a(string.format("\t\t{ At = %s, Path = %s, Time = %s, Style = %q, Direction = %q, Delay = %s, Repeat = %s, Reverses = %s, Goals = { %s } },", tm(e.t), qs(e.path),
				fn(d.time, 4), d.style, d.dir, fn(d.delay, 4), tostring(d.rep), tostring(d.rev), table.concat(d.goals, ", ")))
		end
	end
	a("\t},")
	a("\tViewports = { -- ViewportFrames: their camera, the models in them, the animations played in them")
	for _, v in ipairs(r.viewports or {}) do
		local ms = {}
		for _, m in ipairs(v.models) do ms[#ms + 1] = string.format("{ Name = %s, Rig = %s, Pivot = %s }", qs(m.name), qs(m.rig or ""), m.pivot and X.lit(m.pivot) or "nil") end
		local an = {}
		for _, x in ipairs(v.anims) do
			an[#an + 1] = string.format("{ At = %s, Id = \"rbxassetid://%s\", Rig = %s, Speed = %s, Length = %s, Looped = %s, Played = %s }", tm(x.at), x.id, qs(x.rig), fn(x.speed, 3),
				fn(x.length, 3), tostring(x.looped), fn(x.played or 0, 3))
		end
		local cm = {}
		for _, k in ipairs(v.camMoves or {}) do cm[#cm + 1] = string.format("{ %s, %s, %s }", tm(k[1]), X.lit(k[2]), fn(k[3], 2)) end
		a(string.format("\t\t{ At = %s, Path = %s, Popup = %s, Camera = %s, CameraFOV = %s, CameraPath = %s,", tm(v.at), qs(v.path), tostring(v.popup),
			v.camera and v.camera.cf and X.lit(v.camera.cf) or "nil", v.camera and fn(v.camera.fov or 70, 2) or "nil", v.camera and qs(v.camera.path) or "nil"))
		a("\t\t\tModels = { " .. table.concat(ms, ", ") .. " },")
		a("\t\t\tAnimations = { " .. table.concat(an, ", ") .. " },")
		if #cm > 0 then a("\t\t\tCameraMoves = { " .. table.concat(cm, ", ") .. " }, -- { At, CFrame, FOV }") end
		a("\t\t},")
	end
	a("\t},")
	a("\tUIAnimations = { -- every animation played on a rig in your UI")
	for _, x in ipairs(r.anims or {}) do
		local mk = {}
		for _, m in ipairs(x.markers or {}) do mk[#mk + 1] = string.format("{ %s, %s }", qs(m.name), fn(m.time, 3)) end
		a(string.format("\t\t{ At = %s, Id = \"rbxassetid://%s\", Rig = %s, Priority = %q, Speed = %s, Length = %s, Looped = %s, Played = %s%s },", tm(x.at), x.id, qs(x.rig),
			x.priority or "?", fn(x.speed, 3), fn(x.length, 3), tostring(x.looped), fn(x.played or 0, 3), #mk > 0 and (", Markers = { " .. table.concat(mk, ", ") .. " }") or ""))
	end
	a("\t},")
	a("\tSounds = {")
	for _, e in ipairs(r.events) do
		if e.kind == "sound" and e.data then
			a(string.format("\t\t{ At = %s, Id = \"rbxassetid://%s\", Volume = %s, Speed = %s, On = %s },", tm(e.t), tostring(e.data.id), fn(e.data.volume or 0, 3), fn(e.data.speed or 1, 3), qs(e.path)))
		end
	end
	a("\t},")
	a("}")
	return table.concat(L, "\n")
end

local function __MLUI()
local function mk(cl, p, kids)
	local i = Instance.new(cl)
	for k, v in pairs(p or {}) do if k ~= "Parent" then i[k] = v end end
	for _, c in pairs(kids or {}) do c.Parent = i end
	if p and p.Parent then i.Parent = p.Parent end
	return i
end
local function cor(rad) return mk("UICorner", { CornerRadius = UDim.new(0, rad or 8) }) end
local function strk(c, t) return mk("UIStroke", { Color = c or T.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function pd(p) return mk("UIPadding", { PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p), PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p) }) end
local F, FB, FM = Enum.Font.GothamMedium, Enum.Font.GothamBold, Enum.Font.Code
local function lbl(txt, p)
	local d = { BackgroundTransparency = 1, Text = txt, TextColor3 = T.Text, Font = F, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }
	for k, v in pairs(p or {}) do d[k] = v end
	return mk("TextLabel", d)
end
local function btn(txt, p, fn2)
	local d = { BackgroundColor3 = T.Pan2, Text = txt, TextColor3 = T.Text, Font = F, TextSize = 13, AutoButtonColor = false, Size = UDim2.fromOffset(80, 28) }
	for k, v in pairs(p or {}) do d[k] = v end
	local st = strk()
	local b = mk("TextButton", d, { cor(7), st })
	b.MouseEnter:Connect(function() TS:Create(st, TweenInfo.new(0.12), { Color = T.Acc }):Play() end)
	b.MouseLeave:Connect(function() TS:Create(st, TweenInfo.new(0.12), { Color = T.Stroke }):Play() end)
	if fn2 then b.Activated:Connect(g(fn2)) end
	return b
end
local function hl(gap) return mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap or 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }) end
local function vl(gap) return mk("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, gap or 6), SortOrder = Enum.SortOrder.LayoutOrder }) end

ownGui = mk("ScreenGui", { Name = "MoveLogger", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
local W = math.clamp(vp.X - 24, 360, 660)
local H = math.clamp(vp.Y - 90, 360, 540)
local win = mk("Frame", { Size = UDim2.fromOffset(W, H), Position = UDim2.new(1, -W - 12, 0, 60), BackgroundColor3 = T.Bg, Parent = ownGui }, { cor(12), strk(T.Stroke, 1) })
local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.Pan, Parent = win }, { cor(12) })
mk("Frame", { Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 1, -10), BackgroundColor3 = T.Pan, BorderSizePixel = 0, Parent = bar })
local dot = mk("Frame", { Size = UDim2.fromOffset(9, 9), Position = UDim2.new(0, 12, 0.5, -4), BackgroundColor3 = T.Sub, Parent = bar }, { cor(5) })
lbl("Move Logger 3.34", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(0, 130, 1, 0), Font = FB, TextSize = 13, Parent = bar })
local stat = lbl("idle", { Position = UDim2.fromOffset(150, 0), Size = UDim2.new(1, -230, 1, 0), TextColor3 = T.Sub, TextSize = 11, Parent = bar })
local minB = btn("–", { Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, -62, 0.5, -11), Parent = bar })
local clsB = btn("×", { Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, -32, 0.5, -11), Parent = bar })
local tabs = mk("Frame", { Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 40), BackgroundTransparency = 1, Parent = win }, { hl(6) })
local body = mk("Frame", { Size = UDim2.new(1, -20, 1, -78), Position = UDim2.fromOffset(10, 74), BackgroundTransparency = 1, ClipsDescendants = true, Parent = win })
local pages, tbtns = {}, {}
local function showTab(n)
	for k, p in pairs(pages) do p.Visible = k == n end
	for k, b in pairs(tbtns) do
		b.BackgroundColor3 = k == n and T.Acc or T.Pan2
		b.TextColor3 = k == n and Color3.new(1, 1, 1) or T.Sub
	end
	if UI.onTab then UI.onTab(n) end
end
for i, n in { "Record", "Combat", "Auto", "Moves", "UI", "Settings" } do
	local b = btn(n, { Size = UDim2.fromOffset(math.floor((W - 20 - 30) / 6), 26), LayoutOrder = i, TextSize = 12, Parent = tabs })
	tbtns[n] = b
	pages[n] = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = body })
	b.Activated:Connect(function() showTab(n) end)
end
do
	local drag, sp0, ip
	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag, sp0, ip = true, win.Position, inp.Position
			inp.Changed:Connect(function() if inp.UserInputState == Enum.UserInputState.End then drag = false end end)
		end
	end)
	cn(UIS.InputChanged:Connect(function(inp)
		if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - ip
			win.Position = UDim2.new(sp0.X.Scale, sp0.X.Offset + d.X, sp0.Y.Scale, sp0.Y.Offset + d.Y)
		end
	end))
end
local pill = btn("ML", { Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 12, 0.5, -22), BackgroundColor3 = T.Pan, Font = FB, TextSize = 14, Parent = ownGui })
local pc = pill:FindFirstChildOfClass("UICorner")
if pc then pc.CornerRadius = UDim.new(1, 0) end
local ps = pill:FindFirstChildOfClass("UIStroke")
if ps then ps.Thickness = 2 end
local function toggleWin() win.Visible = not win.Visible end
pill.Activated:Connect(toggleWin)
clsB.Activated:Connect(function() win.Visible = false end)
local mini = false
minB.Activated:Connect(function()
	mini = not mini
	tabs.Visible, body.Visible = not mini, not mini
	win.Size = mini and UDim2.fromOffset(W, 34) or UDim2.fromOffset(W, H)
end)
local tTok = 0
local tLbl = lbl("", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -18), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, TextColor3 = T.Good, TextTransparency = 1, ZIndex = 20, Parent = win })
function toast(m)
	tTok = tTok + 1
	local tok = tTok
	tLbl.Text, tLbl.TextTransparency = m, 0
	task.delay(2, function()
		if tTok ~= tok then return end
		TS:Create(tLbl, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
	end)
end
local function zip(txt)
	local ok, z = pcall(function()
		local ES = game:GetService("EncodingService")
		local c = ES:CompressBuffer(buffer.fromstring(txt), Enum.CompressionAlgorithm.Zstd, 9)
		return buffer.tostring(ES:Base64Encode(c))
	end)
	if ok and type(z) == "string" then return "MLZ1:" .. z end
	return nil
end
Self.zip = zip
function copyText(txt, what, box)
	if C.Zip or #txt > C.ZipOver then
		local z = zip(txt)
		if z then
			what = what .. string.format(" compressed %dKB → %dKB (paste into the decoder)", math.ceil(#txt / 1024), math.ceil(#z / 1024))
			txt = z
			if box and #txt <= 120000 then box.Text = txt end
		elseif #txt > C.ZipOver then
			toast("too big to copy safely (" .. math.ceil(#txt / 1024) .. "KB) and this game has no EncodingService — use Summary or turn off Templates")
			return
		end
	end
	if typeof(setclipboard) == "function" and pcall(setclipboard, txt) then
		toast("copied " .. what)
		return
	end
	if box then
		box:CaptureFocus()
		task.defer(function() box.SelectionStart, box.CursorPosition = 1, #box.Text + 1 end)
		toast("selected " .. what .. " — Ctrl+C")
	else
		toast("no clipboard")
	end
end

---------------------------------------------------------------------------------------------------
sec("record page", function()
	local pg = pages.Record
	local big = lbl("IDLE", { Size = UDim2.new(1, 0, 0, 30), Font = FB, TextSize = 22, Parent = pg })
	-- (3.21) which game adapter is in use
	local adL = lbl("adapter: …", { Size = UDim2.new(0.55, 0, 0, 30), Position = UDim2.new(0.45, 0, 0, 0), TextXAlignment = Enum.TextXAlignment.Right,
		TextSize = 11, Font = FB, TextColor3 = T.Acc, Parent = pg })
	local sub = lbl("Arm, then do a move — or Start / F6.", { Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 16), TextColor3 = T.Sub, TextSize = 11, Parent = pg })
	local row = mk("Frame", { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	local bw = math.floor((W - 20 - 15) / 4)
	local armB = btn("Arm", { Size = UDim2.fromOffset(bw, 30), LayoutOrder = 1, Parent = row }, function() X.plainRec() arm() end)
	local stB = btn("● Start", { Size = UDim2.fromOffset(bw, 30), LayoutOrder = 2, BackgroundColor3 = Color3.fromRGB(60, 28, 34), Parent = row }, function() X.plainRec() startRec("manual") end)
	btn("■ Stop", { Size = UDim2.fromOffset(bw, 30), LayoutOrder = 3, Parent = row }, function()
		if Rec.state == "recording" then stopRec("manual") else setState("idle") end
	end)
	btn("Clear", { Size = UDim2.fromOffset(bw, 30), LayoutOrder = 4, Parent = row }, function()
		table.clear(Hist)
		Sel = 0
		if UI.refreshAll then UI.refreshAll() end
	end)
	armB.TextColor3, stB.TextColor3 = T.Arm, T.Rec
	local arow = mk("Frame", { Position = UDim2.fromOffset(0, 86), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	local advB = btn("Advanced: off", { Size = UDim2.fromOffset(bw, 26), LayoutOrder = 1, TextSize = 10, Parent = arow })
	local hitB = btn("Hit ▶ F9", { Size = UDim2.fromOffset(bw, 26), LayoutOrder = 2, TextSize = 10, BackgroundColor3 = Color3.fromRGB(60, 40, 24), Parent = arow })
	local doneB = btn("✓ Done", { Size = UDim2.fromOffset(bw, 26), LayoutOrder = 3, TextSize = 10, BackgroundColor3 = Color3.fromRGB(28, 48, 32), Parent = arow })
	-- (3.28) the Nightbound session (log while you play)
	local sesB = btn("Session: off", { Size = UDim2.fromOffset(bw, 26), LayoutOrder = 4, TextSize = 10, BackgroundColor3 = Color3.fromRGB(30, 34, 56), Parent = arow })
	local function paintSes()
		local on = (GAME.name == "PW" and X.PWS and X.PWS.on) or (GAME.name == "NB" and X.NBS and X.NBS.on) or (GAME.name ~= "PW" and GAME.name ~= "NB" and X.FGS and X.FGS.on)
		sesB.Text = "Session: " .. (on and "on" or "off")
		sesB.TextColor3 = on and T.Good or T.Sub
	end
	sesB.Activated:Connect(g(function()
		if GAME.name == "PW" then
			if X.PWS.on then X.PWS.stop() else X.PWS.start() end
			paintSes()
			return
		end
		if GAME.name ~= "NB" then
			-- (3.41) every other game: the fighting-game session (Dueling / CombatW adapters, else generic)
			if X.FGS.on then X.FGS.stop() else X.FGS.start() end
			paintSes()
			return
		end
		if X.NBS.on then X.NBS.stop() else X.NBS.start() end
		paintSes()
	end))
	X.paintSes = paintSes
	task.delay(2, function() pcall(paintSes) end)
	local hint = lbl("split startup / hit", { Size = UDim2.new(1, -bw * 4 - 20, 1, 0), LayoutOrder = 5, TextSize = 10, TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = arow })
	local function paintAdv()
		advB.Text = "Advanced: " .. (C.Adv and "on" or "off")
		advB.TextColor3 = C.Adv and T.Good or T.Sub
		local rec = Rec.state == "recording"
		hitB.TextColor3 = (rec and Rec.phase == "startup") and T.Hit or T.Sub
		doneB.TextColor3 = (rec and Rec.phase == "hit") and T.Good or T.Sub
		hint.Text = not C.Adv and "split startup / hit" or (rec and (Rec.phase == "startup" and "wind-up — Hit when it connects" or "hit phase — Done") or "Start = startup · Hit = hit · Done = save")
	end
	advB.Activated:Connect(g(function()
		C.Adv = not C.Adv
		paintAdv()
	end))
	hitB.Activated:Connect(g(function() hitPhase() end))
	doneB.Activated:Connect(g(function()
		if Rec.state == "recording" then stopRec("manual") else toast("nothing recording") end
	end))
	paintAdv()
	UI.nameBox = mk("TextBox", { Position = UDim2.fromOffset(0, 116), Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = T.Pan, PlaceholderText = "move name",
		PlaceholderColor3 = T.Sub, Text = "", TextColor3 = T.Text, Font = F, TextSize = 11, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = pg },
		{ cor(7), strk(), mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
	local chips = mk("Frame", { Position = UDim2.fromOffset(0, 146), Size = UDim2.new(1, 0, 0, 72), BackgroundTransparency = 1, Parent = pg },
		{ mk("UIGridLayout", { CellSize = UDim2.fromOffset(math.floor((W - 20 - 25) / 6), 20), CellPadding = UDim2.fromOffset(5, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local cLabels = {}
	for i, c in pairs(CATS) do
		local ch = mk("Frame", { BackgroundColor3 = T.Pan, LayoutOrder = i, Parent = chips }, { cor(6) })
		mk("Frame", { Size = UDim2.fromOffset(3, 12), Position = UDim2.new(0, 5, 0.5, -6), BackgroundColor3 = CC[c], BorderSizePixel = 0, Parent = ch }, { cor(2) })
		cLabels[c] = lbl(c .. " 0", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -14, 1, 0), TextSize = 9, TextColor3 = T.Sub, Parent = ch })
	end
	local vicL = lbl("victims: —", { Position = UDim2.fromOffset(0, 222), Size = UDim2.new(1, 0, 0, 14), TextSize = 11, TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = pg })
	local feed = mk("Frame", { Position = UDim2.fromOffset(0, 240), Size = UDim2.new(1, 0, 1, -266), BackgroundColor3 = T.Pan, ClipsDescendants = true, Parent = pg }, { cor(8), strk(), pd(7), vl(2) })
	local fLines = {}
	for i = 1, 9 do
		fLines[i] = lbl("", { Size = UDim2.new(1, 0, 0, 13), TextSize = 10, Font = FM, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = i, Parent = feed })
	end
	local fBuf = {}
	local hist = mk("Frame", { Position = UDim2.new(0, 0, 1, -24), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Parent = pg })
	local hLbl = lbl("no moves yet", { Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -64, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, Parent = hist })
	btn("‹", { Size = UDim2.fromOffset(26, 22), Parent = hist }, function() if Sel > 1 then Sel = Sel - 1 if UI.refreshAll then UI.refreshAll() end end end)
	btn("›", { Size = UDim2.fromOffset(26, 22), Position = UDim2.new(1, -26, 0, 0), Parent = hist }, function() if Sel < #Hist then Sel = Sel + 1 if UI.refreshAll then UI.refreshAll() end end end)
	local function line(ev)
		local t = Rec.state == "recording" and (ev.t - Rec.t0) or ev.rt or 0
		local x = string.gsub(string.gsub(string.gsub(ev.text, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")
		return string.format('<font color="#8a90a5">%+6.2f</font> <font color="%s">%-6s</font> %s', t, hex(CC[ev.cat] or T.Text), ev.cat, x)
	end
	local cnt = {}
	local zero = {}
	function UI.refreshRecord()
		local s = Rec.state
		do
			local nm = X.adapterName and X.adapterName() or "generic"
			adL.Text = "adapter: " .. nm
			adL.TextColor3 = nm == "generic" and T.Sub or T.Acc
		end
		if s == "recording" then
			local su = Rec.phase == "startup"
			big.Text = string.format("%s %.2fs", su and "● STARTUP" or "● REC", now() - Rec.t0)
			big.TextColor3, dot.BackgroundColor3 = su and T.Arm or T.Rec, su and T.Arm or T.Rec
			if ps then ps.Color = su and T.Arm or T.Rec end
			sub.Text = su and "wind-up only, no victims — Hit (F9) when it connects" or string.format("%d events · F6 / Stop to end", #Rec.events)
		elseif s == "armed" then
			big.Text, big.TextColor3, dot.BackgroundColor3 = "ARMED", T.Arm, T.Arm
			if ps then ps.Color = T.Arm end
			sub.Text = C.Adv and "will start the STARTUP phase on your next action animation" or "do your move — starts on your next action animation"
		else
			big.Text, big.TextColor3, dot.BackgroundColor3 = "IDLE", T.Text, T.Sub
			if ps then ps.Color = T.Stroke end
			sub.Text = "Arm, then do a move — or Start / F6."
		end
		if not C.PerfHud then
			stat.Text = s == "recording" and string.format("%s %.1fs", Rec.phase == "startup" and "startup" or "rec", now() - Rec.t0) or s
		end
		paintAdv()
		-- (3.16: counted as they came / once per finished move - not recounted every refresh)
		local r0 = Hist[Sel]
		if s == "recording" then
			cnt = X.cnt
		elseif r0 then
			if not r0.cnt then
				local c2 = {}
				for _, ev in pairs(r0.events) do c2[ev.cat] = (c2[ev.cat] or 0) + 1 end
				r0.cnt = c2
			end
			cnt = r0.cnt
		else
			cnt = zero
		end
		for _, c in pairs(CATS) do
			cLabels[c].Text = c .. " " .. (cnt[c] or 0)
			cLabels[c].TextColor3 = (cnt[c] or 0) > 0 and T.Text or T.Sub
		end
		local vn = {}
		if s == "recording" and not Rec.noVic then
			for _, v in pairs(Rec.victims) do vn[#vn + 1] = v.name end
		elseif Hist[Sel] then
			vn = Hist[Sel].victims
		end
		vicL.Text = "victims: " .. (#vn > 0 and table.concat(vn, ", ") or "—")
		local r = Hist[Sel]
		hLbl.Text = r and string.format("#%d/%d · %s · %ss", Sel, #Hist, r.name, fn(r.duration, 2)) or "no moves yet"
	end
	-- (3.16: an event only goes in the list; the lines are redrawn FeedHz times a second, if the window's showing)
	local fDirty = false
	function UI.feed(ev)
		if not C.LiveFeed then return end
		fBuf[#fBuf + 1] = ev
		if #fBuf > #fLines * 4 then fBuf = table.move(fBuf, #fBuf - #fLines + 1, #fBuf, 1, {}) end
		fDirty = true
	end
	function UI.feedDraw()
		if not fDirty then return end
		fDirty = false
		local n = #fBuf
		local first = math.max(1, n - #fLines + 1)
		for i, l in pairs(fLines) do
			local ev = fBuf[first + i - 1]
			l.Text = ev and line(ev) or ""
		end
	end
	function UI.feedFromRec(r)
		fBuf = {}
		local n = r and #r.events or 0
		for i = math.max(1, n - #fLines + 1), n do fBuf[#fBuf + 1] = r.events[i] end
		fDirty = true
		UI.feedDraw()
	end
end)

---------------------------------------------------------------------------------------------------
-- (3.13) Combat tab: one button per thing to log. Pick one, then do it: it starts on your next input / attack, stops
-- by itself when you're done, and the recording is labelled with what it was. Guided goes through all of them.
sec("combat page", function()
	local pg = pages.Combat
	local MODES = {
		{ "M1 chain · miss", "m1", false, "Away from anyone: hold M1 until the whole chain is done. Stops by itself." },
		{ "M1 chain · hit", "m1", true, "Next to a dummy: hold M1 until the whole chain is done. Stops by itself." },
		{ "Downslam · miss", "downslam", false, "M1s, then jump and do the last M1 in the air (the downslam)." },
		{ "Downslam · hit", "downslam", true, "Next to a dummy: M1s, then jump and do the last M1 in the air." },
		{ "Uppercut · miss", "uppercut", false, "M1s with jump held on the last one (the uppercut)." },
		{ "Uppercut · hit", "uppercut", true, "Next to a dummy: M1s with jump held on the last one." },
		{ "Dash · front", "dash", false, "Dash forward (Q / the dash button). Stops 1s after." },
		{ "Dash · front · hit", "dash", true, "Next to a dummy: dash forward into them (Q / the dash button). Keeps going till their hit sounds / knockback are done (2s after)." },
		{ "Dash · back", "dash", false, "Hold back and dash. Stops 1s after." },
		{ "Dash · left", "dash", false, "Hold left and dash. Stops 1s after." },
		{ "Dash · right", "dash", false, "Hold right and dash. Stops 1s after." },
		{ "Block / parry", "block", false, "Hold block while the dummy hits you (or parry). Stops 1.5s after." },
		{ "Other", "other", false, "Anything else (running M1, air combo...). Stops when you're done." },
	}
	local cw = math.floor((W - 20 - 15) / 4)
	local status = lbl("COMBAT", { Size = UDim2.new(1, 0, 0, 22), Font = FB, TextSize = 16, Parent = pg })
	local hint = lbl("Pick what to log. It starts on your next input and stops by itself.", { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 28),
		TextSize = 10, TextColor3 = T.Sub, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = pg })
	local grid = mk("Frame", { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 4 * 26 + 3 * 5), BackgroundTransparency = 1, Parent = pg },
		{ mk("UIGridLayout", { CellSize = UDim2.fromOffset(cw, 26), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local mbtns = {}
	local function paint()
		for i, b in pairs(mbtns) do
			local on = X.focus and X.focus.idx == i
			b.BackgroundColor3 = on and T.Acc or T.Pan2
			b.TextColor3 = on and Color3.new(1, 1, 1) or (MODES[i][3] and T.Hit or T.Text)
		end
	end
	local function pick(i)
		local m = MODES[i]
		if Rec.state == "recording" then stopRec("manual") end
		X.focus = { kind = m[2], label = m[1], hit = m[3], idx = i }
		if UI.nameBox then UI.nameBox.Text = m[1] end
		X.setName = m[1]
		arm()
		hint.Text = (X.queue and ("Guided " .. X.queue.at .. "/" .. #MODES .. " · ") or "") .. m[1] .. ": " .. m[4]
		paint()
		if UI.refreshCombat then pcall(UI.refreshCombat) end
	end
	for i, m in ipairs(MODES) do
		mbtns[i] = btn(m[1], { LayoutOrder = i, TextSize = 10, Parent = grid }, function()
			X.queue = nil
			pick(i)
		end)
	end
	local row = mk("Frame", { Position = UDim2.fromOffset(0, 52 + 119 + 6), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	local function stopAll()
		X.queue = nil
		X.focus = nil
		if UI.nameBox then UI.nameBox.Text = "" end
		if Rec.state == "recording" then stopRec("manual") else setState("idle") end
		hint.Text = "Stopped. Pick what to log next."
		paint()
		if UI.refreshCombat then pcall(UI.refreshCombat) end
	end
	btn("Guided ▶ all", { Size = UDim2.fromOffset(cw, 26), LayoutOrder = 1, TextSize = 10, BackgroundColor3 = Color3.fromRGB(28, 48, 32), Parent = row }, function()
		X.queue = { at = 1 }
		pick(1)
	end)
	btn("■ Stop", { Size = UDim2.fromOffset(cw, 26), LayoutOrder = 2, TextSize = 10, Parent = row }, stopAll)
	btn("Copy breakdown", { Size = UDim2.fromOffset(cw, 26), LayoutOrder = 3, TextSize = 10, BackgroundColor3 = T.Acc, Parent = row }, function()
		local r = nil
		for k = #Hist, 1, -1 do if Hist[k].focus then r = Hist[k] break end end
		r = r or Hist[Sel]
		if not r then return toast("nothing logged yet") end
		local ok, s = X.outOf(r, "combat")
		if not ok then return toast("failed: " .. tostring(s)) end
		copyText(s, "combat breakdown of #" .. r.index, nil)
	end)
	-- (every Combat-tab recording, in full, as one .txt - what to send)
	btn("Export .txt", { Size = UDim2.fromOffset(cw, 26), LayoutOrder = 4, TextSize = 10, BackgroundColor3 = T.Acc, Parent = row }, function()
		local o, n = {}, 0
		for _, r in pairs(Hist) do
			if r.focus then
				n = n + 1
				local ok, s = X.outOf(r, "moveTable")
				s = ok and s or "-- failed"
				o[#o + 1] = (r.label or r.name) .. ":"
				o[#o + 1] = ""
				o[#o + 1] = Self.zip(s) or s
				o[#o + 1] = ""
			end
		end
		if n == 0 then return toast("no Combat-tab recordings yet") end
		local txt = table.concat(o, "\n")
		local saved = typeof(writefile) == "function" and pcall(writefile, "MoveLogger_combat.txt", txt)
		if typeof(setclipboard) == "function" and pcall(setclipboard, txt) then
			toast(string.format("copied %d combat log(s) (%dKB)%s", n, math.ceil(#txt / 1024), saved and " · saved MoveLogger_combat.txt" or ""))
		elseif saved then
			toast("saved MoveLogger_combat.txt (" .. n .. ")")
		else
			toast("no clipboard")
		end
	end)
	local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 52 + 119 + 6 + 30), Size = UDim2.new(1, 0, 1, -(52 + 119 + 6 + 30)), BackgroundColor3 = T.Pan,
		ScrollBarThickness = 4, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = pg },
		{ cor(8), pd(6), vl(2) })
	local lines = {}
	local function setLines(t)
		for i, s in ipairs(t) do
			local l = lines[i]
			if not l then
				l = lbl("", { Size = UDim2.new(1, 0, 0, 13), TextSize = 10, Font = FM, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = i, Parent = list })
				lines[i] = l
			end
			l.Text = s
			l.Visible = true
		end
		for i = #t + 1, #lines do lines[i].Visible = false end
	end
	-- the swings in a recording, one short line each
	local function swingLines(evs, t0, live)
		local o = {}
		local sw = {}
		for _, e in pairs(evs) do
			if e.cat == "ANIM" and e.who == "YOU" and not e.data.kind and not e.data.looped and X.ACT[e.data.priority or ""] then sw[#sw + 1] = e end
		end
		if live then
			-- (live: also what's been seen playing)
			for _, r in pairs(X.seenList or {}) do
				if r.who == "YOU" and not r.looped and X.ACT[r.prio] then
					local st = r.first - (r.tp or 0) / math.max(r.speed or 1, 0.05)
					local dup = false
					for _, e in pairs(sw) do if e.data.id == r.id and math.abs((e.t - t0) - st) < 0.35 then dup = true break end end
					if not dup then sw[#sw + 1] = { t = t0 + st, data = { id = r.id, length = r.len } } end
				end
			end
		end
		table.sort(sw, function(a, b) return a.t < b.t end)
		for k, s in ipairs(sw) do
			local st = s.t - t0
			local nx = sw[k + 1]
			local stop = nx and (nx.t - t0) or (st + 0.8)
			local dmg, n = 0, 0
			for _, e in pairs(evs) do
				local et = e.t - t0
				if e.cat == "HIT" and e.who ~= "YOU" and (e.data.amount or 0) > 0 and et >= st and et < stop then dmg = dmg + e.data.amount n = n + 1 end
			end
			o[#o + 1] = string.format("swing %d  @%5.2fs  %s  %s%s", k, st, nx and string.format("next +%.2fs", (nx.t - s.t)) or "last      ",
				n > 0 and string.format("HIT %s", fn(dmg, 1)) or "miss", s.data.air and "  (air)" or (s.data.jump and "  (jump)" or ""))
			o[#o + 1] = "   rbxassetid://" .. tostring(s.data.id)
		end
		local inputs = 0
		for _, e in pairs(evs) do if e.cat == "INPUT" and e.data.kind ~= "up" then inputs = inputs + 1 end end
		table.insert(o, 1, string.format("%d swing(s) · %d input(s)", #sw, inputs))
		return o
	end
	function UI.refreshCombat()
		if Rec.state == "recording" and Rec.focus then
			status.Text = string.format("● %s  %.1fs", Rec.focus.label, now() - Rec.t0)
			status.TextColor3 = T.Rec
			setLines(swingLines(Rec.events, Rec.t0, true))
		elseif Rec.state == "armed" and X.focus then
			status.Text = "ARMED · " .. X.focus.label
			status.TextColor3 = T.Arm
		else
			status.Text = "COMBAT"
			status.TextColor3 = T.Text
		end
		if Rec.state ~= "recording" then
			local r = nil
			for k = #Hist, 1, -1 do if Hist[k].focus then r = Hist[k] break end end
			if r then
				local t = swingLines(r.events, r.t0 or 0, false)
				table.insert(t, 1, string.format("last: #%d %s · %.2fs", r.index, r.label or r.name, r.duration or 0))
				setLines(t)
			else
				setLines({ "nothing logged here yet" })
			end
		end
		paint()
	end
	-- after a Combat-tab recording: Guided moves on to the next
	function UI.afterCombat(rec)
		if X.queue then
			X.queue.at = X.queue.at + 1
			if X.queue.at > #MODES then
				X.queue = nil
				X.focus = nil
				if UI.nameBox then UI.nameBox.Text = "" end
				setState("idle")
				hint.Text = "Guided done - Export .txt to send them all."
				toast("guided: all done")
			else
				pick(X.queue.at)
			end
		else
			-- (the same again until you pick another or Stop)
			if X.focus and Rec.state ~= "recording" then
				if UI.nameBox then UI.nameBox.Text = X.focus.label end
				arm()
			end
		end
		pcall(UI.refreshCombat)
	end
	UI.refreshCombat()
end)

---------------------------------------------------------------------------------------------------
-- (3.19 / 3.20) Auto tab (Myotherbg, Strike, Chaos - in your private server): tick characters and Start - for each it switches you to it (the
-- game's own character menu call), puts a dummy in front of you, and uses every move (the hotbar's own "Console Move"
-- call), each one its own recording, labelled "<character> / <move> · hit" (and "· miss" facing away, if on); then the
-- awakening (recorded too) and the ultimate's moves. With "Private server powers" it turns on No Cooldown / Infinite
-- Awakening, spawns dummies and gives / activates the awakening itself. Each character's recordings are saved to
-- MoveLogger_auto_<character>.txt as soon as it's done; "Copy all" puts every one on the clipboard.
sec("auto page", function()
	local pg = pages.Auto
	local A = { on = false, sel = {}, miss = false, vip = true, notes = {}, texts = {}, done = 0, total = 0 }
	X.auto = A
	-- (its characters, if Info can't be read here)
	local FALLBACK = {
		{ key = "Bald", name = "The Strongest Hero", base = { "Normal Punch", "Consecutive Punches", "Shove", "Uppercut" }, ult = { "Death Counter", "Table Flip", "Serious Punch", "Omni Directional Punch" } },
		{ key = "KJ", name = "KJ", base = { "Ravage", "Swift Sweep", "Collateral Ruin", "Spiraling Storm" }, ult = { "Stoic Bomb", "20-20-20 Dropkick", "Five Seasons", "Unlimited Flex Works" } },
		{ key = "Pirate", name = "The Strongest Pirate", base = { "Sweep", "Shatter", "Blast Clutch", "Tremmor", "Spine Splitter" }, ult = {} },
		{ key = "Hunter", name = "Hero Hunter", base = { "Flowing Water", "Lethal Whirlwind Stream", "Hunter's Grasp", "Prey's Peril" }, ult = { "Water Stream Cutting Fist", "The Final Hunt", "Rock Splitting Fist", "Crushed Rock" } },
		{ key = "Monster", name = "Monster", base = { "Doom Dive", "Crowd Buster", "Hammer Heel", "Binding Cloth" }, ult = { "Hunter's Mark", "Great Fajin", "God Slayer", "Sky Ripping Fist" } },
		{ key = "Zombie", name = "Zombie", base = { "Grave Maker", "Blast Breaker", "Point Blank", "Crossfire" }, ult = { "Arsenal", "Sky High", "Stay Put", "Devastation", "Phantom Frenzy", "High Caliber", "Intervention" } },
		{ key = "Purple", name = "Purple", base = { "Bullet Barrage", "Vanishing Kick", "Whirlwind Drop", "Head First" }, ult = { "Grand Fissure", "Twin Fangs", "Earth Splitting Strike", "Last Breath" } },
		{ key = "Cyborg", name = "Cyborg", base = { "Machine Gun Blows", "Ignition Burst", "Blitz Shot", "Jet Dive" }, ult = { "Thunder Kick", "Speedblitz Dropkick", "Flamewave Cannon", "Incinerate" } },
		{ key = "Ninja", name = "Ninja", base = { "Flash Strike", "Whirlwind Kick", "Scatter", "Explosive Shuriken" }, ult = { "Twinblade Rush", "Straight On", "Carnage", "Fourfold Flashstrike" } },
		{ key = "Batter", name = "Batter", base = { "Homerun", "Beatdown", "Grand Slam", "Foul Ball" }, ult = { "Savage Tornado", "Brutal Beatdown", "Strength Difference", "Death Blow" } },
		{ key = "Blade", name = "Blade", base = { "Quick Slice", "Atmos Cleave", "Pinpoint Cut", "Split Second Counter" }, ult = { "Sunset", "Solar Cleave", "Sunrise", "Atomic Slash" } },
		{ key = "Esper", name = "Esper", base = { "Crushing Pull", "Windstorm Fury", "Stone Coffin", "Expulsive Push" }, ult = { "Cosmic Strike", "Psychic Ricochet", "Terrible Tornado", "Sky Snatcher" } },
		{ key = "Tech", name = "Tech", base = { "Weboom", "Plasma Cannon", "Trinity Tear", "Twin Burst" }, ult = { "Photon Edge", "Photon Dive", "Conquest", "Missiles" } },
		{ key = "Sorcerer", name = "Sorcerer", base = { "Infinity", "Repulse", "Erase", "Attract" }, ult = {} },
	}

	-- what the Auto tab does in each game: its characters, how you switch to one, how a move / the awakening is used,
	-- its private-server powers (no cooldowns, a full awakening bar, dummies)
	local RENV = (typeof(getrenv) == "function" and getrenv()) or nil
	local function gshared() return (RENV and RENV.shared) or shared end
	local AD = {}
	-- Myotherbg (TSB-style)
	do
		local function comm() local c = me() return c and c:FindFirstChild("Communicate") end
		local function send(t) local c = comm() if c then c:FireServer(t) return true end return false end
		local function vip(power, result) return send({ Goal = "VIP Server Power", power = power, result = result }) end
		local function toolFor(name)
			for _, where in { LP:FindFirstChild("Backpack"), me() } do
				if where then
					for _, t in where:GetChildren() do
						if t:IsA("Tool") and (t.Name == name or t:GetAttribute("Name") == name) then return t end
					end
				end
			end
			return nil
		end
		AD.TSB = {
			name = "Myotherbg",
			ok = function() return comm() ~= nil end,
			sets = function()
				local ok, info = pcall(function() return require(REP:FindFirstChild("Info")) end)
				local list = {}
				if ok and type(info) == "table" and type(info.Skillsets) == "table" then
					for k, v in pairs(info.Skillsets) do
						if type(v) == "table" and not v.Exclude and type(v.Base) == "table" and (#v.Base > 0 or (type(v.Ultimate) == "table" and #v.Ultimate > 0)) then
							list[#list + 1] = { key = k, name = v.Name or k, base = v.Base, ult = type(v.Ultimate) == "table" and v.Ultimate or {}, order = v.Order or 99 }
						end
					end
					table.sort(list, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.key < b.key end)
				end
				if #list == 0 then list = FALLBACK end
				return list
			end,
			switch = function(s) return send({ Goal = "Change Character", Character = s.key }) end,
			ready = function(s) local f = s.base[1] or s.ult[1] return f == nil or toolFor(f) ~= nil end,
			awakened = function(s) return s.ult[1] ~= nil and toolFor(s.ult[1]) ~= nil end,
			moves = function(s, ult)
				local o = {}
				for _, mv in ipairs(ult and s.ult or s.base) do
					o[#o + 1] = { name = mv, use = function()
						local tool = toolFor(mv)
						if not tool then return false end
						local cp = nil
						pcall(function() local sh = gshared() if sh and sh.GetCrushingPullHit then cp = sh.GetCrushingPullHit(tool) end end)
						send({ Goal = "Console Move", CrushingPull = cp, Tool = tool })
						task.wait(0.15)
						send({ Goal = "Console Move End", Tool = tool })
						return true
					end }
				end
				return o
			end,
			awaken = function(s, powers)
				if not powers then return false end
				vip("Give Awakening", true)
				task.wait(0.4)
				vip("Activate Awakening", true)
				return true
			end,
			unawaken = function(s, powers) if powers then vip("Remove Awakening", true) end end,
			powers = function(on) vip("No Cooldown", on) vip("Infinite Awakening", on) end,
			dummy = function() vip("Spawn Dummy", true) end,
		}
	end
	-- Strike (Trinity: SwapCharacters / Skills "UseSkill" / Mode "Activate" / PSRemote RunCommand)
	do
		local function remote(n) local rm = REP:FindFirstChild("Remotes") return rm and rm:FindFirstChild(n) end
		local function run(cat, cmd, target, value)
			local ps = remote("PSRemote")
			if not ps then return false end
			local ok, r = pcall(function() return ps:InvokeServer("RunCommand", cat, cmd, target, value) end)
			return ok and r
		end
		local function toolFor(name)
			for _, where in { LP:FindFirstChild("Backpack"), me() } do
				if where then
					local t = where:FindFirstChild(name)
					if t and t:IsA("Tool") then return t end
				end
			end
			return nil
		end
		AD.Strike = {
			name = "Strike",
			ok = function() return remote("SwapCharacters") ~= nil and remote("Skills") ~= nil end,
			sets = function()
				local list = {}
				local ok, chars = pcall(function() return require(REP:WaitForChild("Trinity"))("Characters") end)
				if not (ok and type(chars) == "table") then
					ok, chars = pcall(function() return require(REP.Modules.Configs.Characters) end)
				end
				if ok and type(chars) == "table" then
					for k, v in pairs(chars) do
						if type(v) == "table" and not v.Disable and type(v.Skills) == "table" then
							list[#list + 1] = { key = k, name = v.DropdownName or k, base = v.Skills.Base or {}, ult = v.Skills.Awakening or {}, order = v.LayoutOrder or 99 }
						end
					end
					table.sort(list, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.key < b.key end)
				end
				return list
			end,
			switch = function(s) local r = remote("SwapCharacters") if r then r:FireServer("SwapCharacter", s.key) return true end return false end,
			ready = function(s) local f = s.base[1] return f == nil or toolFor(f) ~= nil end,
			awakened = function(s) return s.ult[1] ~= nil and toolFor(s.ult[1]) ~= nil end,
			moves = function(s, ult)
				local o = {}
				for _, mv in ipairs(ult and s.ult or s.base) do
					o[#o + 1] = { name = mv, use = function()
						local r = remote("Skills")
						if not (r and toolFor(mv)) then return false end
						r:FireServer("UseSkill", mv)
						return true
					end }
				end
				return o
			end,
			awaken = function(s, powers)
				local r = remote("Mode")
				if not r then return false end
				r:FireServer("Activate")
				return true
			end,
			unawaken = function() end,
			powers = function(on)
				local id = tostring(LP.UserId)
				run("PlayerCommands", "NoCooldowns", id, on)
				run("PlayerCommands", "InfAwakening", id, on)
			end,
			dummy = function() run("DummyCommands", "SpawnDummy", "DummyCommands", true) end,
		}
	end
	-- Chaos (Packet: the moveset's own move objects, Reset.Fire(moveset) to switch, PScommands R)
	do
		local function sh() return REP:FindFirstChild("Shared") end
		local function entity()
			local ok, e = pcall(function() return require(sh().Modules.Game.getEntity)(LP) end)
			return ok and e or nil
		end
		local function ps(key, value)
			local ok = pcall(function() sh().Modules.Utilities.PScommands.R:FireServer(key, value) end)
			return ok
		end
		local function bySlot(t)
			local o = {}
			for name, mv in pairs(t or {}) do
				if type(mv) == "table" then o[#o + 1] = { name = name, mv = mv, slot = tostring(rawget(mv, "inputName") or "") } end
			end
			table.sort(o, function(a, b)
				local sa, sb = tonumber(a.slot), tonumber(b.slot)
				if sa and sb then return sa < sb end
				if sa or sb then return sa ~= nil end
				return a.name < b.name
			end)
			return o
		end
		local function press(mv)
			if type(mv) == "function" then mv(true) task.wait(0.15) mv(false) return true end
			if type(mv) == "table" and mv.Input then
				mv:Input(true)
				task.wait(0.15)
				mv:Input(false)
				return true
			end
			return false
		end
		AD.Chaos = {
			name = "Chaos",
			ok = function() return sh() ~= nil and sh():FindFirstChild("Movesets") ~= nil end,
			sets = function()
				local list = {}
				local ms = sh() and sh():FindFirstChild("Movesets")
				local mv = sh() and sh():FindFirstChild("Moves")
				for i, m in ipairs(ms and ms:GetChildren() or {}) do
					if m:IsA("ModuleScript") then
						local base, ult = {}, {}
						local f = mv and mv:FindFirstChild(m.Name)
						for _, c in ipairs(f and f:FindFirstChild("Base") and f.Base:GetChildren() or {}) do base[#base + 1] = c.Name end
						for _, c in ipairs(f and f:FindFirstChild("Awaken") and f.Awaken:GetChildren() or {}) do ult[#ult + 1] = c.Name end
						list[#list + 1] = { key = m.Name, name = m.Name, base = base, ult = ult, order = i }
					end
				end
				return list
			end,
			switch = function(s)
				if LP:GetAttribute("Moveset") == s.key then return true end
				local ok = pcall(function() require(sh().Services.Reset).Fire(s.key) end)
				return ok
			end,
			ready = function(s)
				local e = entity()
				return LP:GetAttribute("Moveset") == s.key and e and e.moveset and e.moveset.baseMoves and next(e.moveset.baseMoves) ~= nil
			end,
			awakened = function(s)
				-- (the hotbar's first slot holds one of the awakening's moves)
				local e = entity()
				local ok, slot = pcall(function() return require(sh().Services.Hotbar):GetSlot("1") end)
				local act = ok and type(slot) == "table" and slot.Action or nil
				if act == nil then return false end
				for _, x in pairs(e and e.moveset and e.moveset.awakenMoves or {}) do
					if x == act then return true end
				end
				return false
			end,
			moves = function(s, ult)
				local e = entity()
				local o = {}
				for _, r in ipairs(bySlot(e and e.moveset and (ult and e.moveset.awakenMoves or e.moveset.baseMoves))) do
					o[#o + 1] = { name = r.name, use = function()
						local e2 = entity()
						local t = e2 and e2.moveset and (ult and e2.moveset.awakenMoves or e2.moveset.baseMoves)
						return press(t and t[r.name] or r.mv)
					end }
				end
				return o
			end,
			awaken = function(s, powers)
				if powers then ps("AddUltimate", true) task.wait(0.4) end
				local ok, data = pcall(function() return require(sh().Services.Input):GetInputData("Awakening") end)
				if ok and data and data.Action then return press(data.Action) end
				local e = entity()
				local a = e and e.moveset and e.moveset.coreMoves and e.moveset.coreMoves.Awakening
				return press(a)
			end,
			unawaken = function(s, powers) if powers then ps("RemoveUltimate", true) end end,
			powers = function(on) ps("DisableAbilCD", on) ps("InfUltimate", on) end,
			dummy = function() ps("SpawnDummy", true) end,
		}
	end
	-- (3.35) Kage (same framework as Chaos: the moveset's own move objects; switch with Moveset.switchServer; its
	-- private-server panel: psSetNumber / psSetBool / psAction)
	do
		local function sh() return REP:FindFirstChild("Shared") end
		local function entity()
			local ok, e = pcall(function() return require(sh().Modules.Game.getEntity)(LP) end)
			return ok and e or nil
		end
		local function pkt(mod, key) local ok, m = pcall(function() return require(REP.Remotes[mod]) end) return ok and m and m[key] or nil end
		local function psNum(k, v) local p = pkt("PrivateServer", "psSetNumber") if p then pcall(p.Fire, p, k, v) end end
		local function psBool(k, v) local p = pkt("PrivateServer", "psSetBool") if p then pcall(p.Fire, p, k, v) end end
		local function psAct(k) local p = pkt("PrivateServer", "psAction") if p then pcall(p.Fire, p, k, "") end end
		local function attrHas(k)
			local ok, v = pcall(function() return require(sh().Modules.Utilities.Attribute):Has(LP, k) end)
			if ok then return v == true end
			return LP:GetAttribute(k) ~= nil
		end
		local function press(mv)
			if type(mv) == "table" and mv.Input then
				mv:Input(true)
				task.wait(0.15)
				mv:Input(false)
				return true
			end
			return false
		end
		local function bySlot(t)
			local o = {}
			for name, mv in pairs(t or {}) do
				if type(mv) == "table" then o[#o + 1] = { name = name, mv = mv, slot = tostring(rawget(mv, "inputName") or "") } end
			end
			table.sort(o, function(a, b)
				local sa, sb = tonumber(a.slot), tonumber(b.slot)
				if sa and sb then return sa < sb end
				if sa or sb then return sa ~= nil end
				return a.name < b.name
			end)
			return o
		end
		AD.Kage = {
			name = "Kage",
			ok = function() return sh() ~= nil and sh():FindFirstChild("Movesets") ~= nil and REP:FindFirstChild("Remotes") ~= nil and REP.Remotes:FindFirstChild("PrivateServer") ~= nil end,
			sets = function()
				local list = {}
				local ms = sh() and sh():FindFirstChild("Movesets")
				local mv = sh() and sh():FindFirstChild("Moves")
				for i, m in ipairs(ms and ms:GetChildren() or {}) do
					if m:IsA("ModuleScript") then
						local base, ult = {}, {}
						local f = mv and mv:FindFirstChild(m.Name)
						for _, c in ipairs(f and f:FindFirstChild("Base") and f.Base:GetChildren() or {}) do base[#base + 1] = c.Name end
						for _, c in ipairs(f and f:FindFirstChild("Awaken") and f.Awaken:GetChildren() or {}) do ult[#ult + 1] = c.Name end
						-- (a moveset with no moves of its own - Shadow - is left out)
						if #base > 0 then list[#list + 1] = { key = m.Name, name = m.Name, base = base, ult = ult, order = i } end
					end
				end
				return list
			end,
			switch = function(s)
				if LP:GetAttribute("Moveset") == s.key then return true end
				local p = pkt("Moveset", "switchServer")
				if p then
					local ok = pcall(p.Fire, p, s.key)
					if ok then return true end
				end
				local ok = pcall(function() require(sh().Services.Reset).Fire(s.key) end)
				return ok
			end,
			ready = function(s)
				local e = entity()
				return LP:GetAttribute("Moveset") == s.key and e and e.moveset and e.moveset.baseMoves and next(e.moveset.baseMoves) ~= nil
			end,
			awakened = function(s) return attrHas("inAwakening") end,
			moves = function(s, ult)
				local e = entity()
				local o = {}
				for _, r in ipairs(bySlot(e and e.moveset and (ult and e.moveset.awakenMoves or e.moveset.baseMoves))) do
					o[#o + 1] = { name = r.name, use = function()
						local e2 = entity()
						local t = e2 and e2.moveset and (ult and e2.moveset.awakenMoves or e2.moveset.baseMoves)
						return press(t and t[r.name] or r.mv)
					end }
				end
				return o
			end,
			awaken = function(s, powers)
				if powers then psAct("AddChargeAll") task.wait(0.4) end
				local ok, data = pcall(function() return require(sh().Services.Input):GetInputData("Awakening") end)
				if ok and type(data) == "table" and data.Action then return press(data.Action) end
				return false
			end,
			unawaken = function(s, powers) if powers then psAct("RemoveChargeAll") end end,
			powers = function(on)
				psNum("Ability Cooldown", on and 0 or 1)
				psNum("Dash Cooldown", on and 0 or 1)
				psBool("Usable Without Charge", on and true or false)
			end,
			dummy = function() psAct("SpawnDummy") end,
		}
	end
	-- (3.22) ZBG (Communicate {"CharacterSelection", key} to switch; moves are the Tools on your hotbar - used the way
	-- the game's "auto use" does it: equipped, then HoldingCommunication for the release; G awakens; private-server
	-- commands are Communicate {"PsCommands", name, on})
	do
		local function comm() local c = me() return c and c:FindFirstChild("Communicate") end
		local function send(t) local c = comm() if c then c:FireServer(t) return true end return false end
		local function ps(cmd, on) return send({ "PsCommands", cmd, on }) end
		local function tools()
			local o, seen = {}, {}
			for _, where in { LP:FindFirstChild("Backpack"), me() } do
				if where then
					for _, t in where:GetChildren() do
						if t:IsA("Tool") and not seen[t.Name] then seen[t.Name] = true o[#o + 1] = t end
					end
				end
			end
			-- (in hotbar order: the slot whose label shows the tool's name)
			local slot = {}
			pcall(function()
				local hb = PG:FindFirstChild("Hotbar")
				local f = hb and hb:FindFirstChild("Backpack") and hb.Backpack:FindFirstChild("Hotbar")
				for _, b in f and f:GetChildren() or {} do
					if b:IsA("GuiButton") then
						local tn = b:FindFirstChild("ToolName")
						local txt = (tn and tn:IsA("TextLabel") and tn.Text ~= "" and tn.Text) or (b:IsA("TextButton") and b.Text) or ""
						if txt ~= "" then slot[txt] = tonumber(b.Name) end
					end
				end
			end)
			table.sort(o, function(a, b)
				local sa, sb = slot[a.Name], slot[b.Name]
				if sa and sb then return sa < sb end
				if sa or sb then return sa ~= nil end
				return a.Name < b.Name
			end)
			return o
		end
		local function toolFor(n) for _, t in tools() do if t.Name == n then return t end end return nil end
		local CHARS = {
			{ "Goku", "Earths Hero" }, { "Jiren", "Buff Alien" }, { "Brolyy", "Legend Warrior" }, { "Cell", "Perfect Being" },
			{ "Piccolo", "Demon King" }, { "Beerus", "God of Destruction" }, { "Vegeta", "Honored Prince" }, { "Hit", "Time Assassin" },
			{ "GokuBlack", "Mortal Slayer" }, { "Gohan", "Heroic Scholar" }, { "Trunks", "Future Warrior" }, { "Gojo", "Gojo" }, { "Sukuna", "Sukuna" },
		}
		local autoUse = false
		AD.ZBG = {
			name = "ZBG",
			ok = function() return comm() ~= nil and REP:FindFirstChild("RemoteEvents") ~= nil and REP.RemoteEvents:FindFirstChild("ReplicationRequest") ~= nil end,
			sets = function()
				local list = {}
				for i, c in ipairs(CHARS) do
					-- (its moves are whatever lands on your hotbar once you're it; the awakening's are the new ones after)
					list[#list + 1] = { key = c[1], name = c[2], base = { "(hotbar)" }, ult = { "(awakening hotbar)" }, order = i }
				end
				return list
			end,
			switch = function(s)
				if LP:GetAttribute("Character") == s.key then return true end
				return send({ "CharacterSelection", s.key })
			end,
			ready = function(s) return LP:GetAttribute("Character") == s.key and #tools() > 0 end,
			awakened = function(s)
				if not s._base then return false end
				for _, t in tools() do if not s._base[t.Name] then return true end end
				return false
			end,
			moves = function(s, ult)
				local list = tools()
				if not ult then
					s._base = {}
					for _, t in list do s._base[t.Name] = true end
				else
					local new = {}
					for _, t in list do if not (s._base and s._base[t.Name]) then new[#new + 1] = t end end
					if #new > 0 then list = new end
				end
				local o = {}
				for _, t in list do
					local mv = t.Name
					o[#o + 1] = { name = mv, use = function()
						local tool = toolFor(mv)
						local h = me() and me():FindFirstChildOfClass("Humanoid")
						if not (tool and h) then return false end
						if not autoUse then autoUse = true send({ "AutoUse", true }) task.wait(0.1) end
						if tool.Parent == me() then h:UnequipTools() task.wait(0.05) end
						h:EquipTool(tool)
						task.wait(0.15)
						pcall(function() REP.RemoteEvents.HoldingCommunication:FireServer(tool) end)
						return true
					end }
				end
				return o
			end,
			awaken = function(s, powers)
				if powers then ps("Awakening one", true) task.wait(0.5) end
				send({ "InputBegan", Enum.KeyCode.G })
				task.wait(0.1)
				send({ "InputEnded", Enum.KeyCode.G })
				return true
			end,
			unawaken = function(s, powers) if powers then ps("RemoveUltimates", true) end end,
			powers = function(on) ps("NoCooldowns", on) ps("InfAwe", on) end,
			dummy = function() ps("SpawnDummy", true) end,
		}
	end
	-- (3.22) RED (first-person, obfuscated client): no characters / skill tools - the "characters" here are what you do
	-- with your loadout (melee, gun, movement), each action pressed as real input (VirtualInputManager) on the keys in
	-- Settings → "RED keys"; the camera is turned onto the dummy (first-person aim follows the camera); private-server
	-- commands go through its conch console (InfBullets, SpawnEntity MediumDummy)
	do
		local VIM = nil
		pcall(function() VIM = game:GetService("VirtualInputManager") end)
		local function keys()
			local o = {}
			for pair in string.gmatch(tostring(C.RedKeys or ""), "[^,]+") do
				local k, v = string.match(pair, "^%s*([%w_]+)%s*=%s*([%w_]+)%s*$")
				if k and v then
					if v == "MouseButton1" then o[string.upper(k)] = { mouse = 0 }
					elseif v == "MouseButton2" then o[string.upper(k)] = { mouse = 1 }
					else
						local ok, kc = pcall(function() return Enum.KeyCode[v] end)
						if ok and kc then o[string.upper(k)] = { code = kc } end
					end
				end
			end
			return o
		end
		local function hit(action, on)
			local k = keys()[action]
			if not (k and VIM) then return false end
			local cam = workspace.CurrentCamera
			local vs = cam and cam.ViewportSize or Vector2.new(800, 600)
			if k.mouse then VIM:SendMouseButtonEvent(vs.X / 2, vs.Y / 2, k.mouse, on, game, 0)
			else VIM:SendKeyEvent(on, k.code, false, game) end
			return true
		end
		local function tap(action, hold)
			if not hit(action, true) then return false end
			task.wait(hold or 0.08)
			hit(action, false)
			return true
		end
		local function conch(name, args)
			local cn = REP:FindFirstChild("conch_networking")
			local r = cn and cn:FindFirstChild("invoke_server_command")
			if not r then return false end
			pcall(function() r:FireServer({ invoke_id = 900000 + math.random(1, 99999), name = name, args = args }) end)
			return true
		end
		local aimTo, aimUntil = nil, 0
		local bound = false
		local function aim(target)
			aimTo, aimUntil = target, now() + 3.5
			if bound then return end
			bound = true
			pcall(function()
				RS:BindToRenderStep("MoveLoggerAim", Enum.RenderPriority.Last.Value + 5, function()
					local cam = workspace.CurrentCamera
					if not cam or now() > aimUntil or not aimTo then return end
					local p = typeof(aimTo) == "Instance" and aimTo.Position or aimTo
					cam.CFrame = CFrame.lookAt(cam.CFrame.Position, p)
				end)
			end)
		end
		local SETS_RED = {
			{ key = "Melee", name = "Melee", acts = {
				{ "Attack", function() return tap("MELEE") end },
				{ "Double attack", function() if not tap("MELEE") then return false end task.wait(0.4) return tap("MELEE") end },
				{ "Parry", function() return tap("PARRY") end },
				{ "Slide attack", function() if not hit("SLIDE", true) then return false end task.wait(0.25) tap("MELEE") task.wait(0.5) hit("SLIDE", false) return true end },
			} },
			{ key = "Gun", name = "Gun", acts = {
				{ "Draw + fire", function() return tap("GUN", 2.2) end },
				{ "Quick fire", function() return tap("GUN", 0.1) end },
			} },
			{ key = "Movement", name = "Movement", acts = {
				{ "Slide", function() return tap("SLIDE", 0.9) end },
				{ "Dash", function() return tap("DASH") end },
				{ "Grapple", function() return tap("AUGMENT", 0.9) end },
				{ "Jump", function() return tap("JUMP", 0.15) end },
			} },
		}
		AD.RED = {
			name = "RED",
			ok = function() local am = REP:FindFirstChild("Assets") return am ~= nil and am:FindFirstChild("ModuleScripts") ~= nil and VIM ~= nil end,
			sets = function()
				local list = {}
				for i, s in ipairs(SETS_RED) do
					local b = {}
					for _, x in ipairs(s.acts) do b[#b + 1] = x[1] end
					list[#list + 1] = { key = s.key, name = s.name, base = b, ult = {}, order = i, acts = s.acts }
				end
				return list
			end,
			switch = function() return true end,
			ready = function() return me() ~= nil end,
			awakened = function() return false end,
			moves = function(s, ult)
				local o = {}
				if ult then return o end
				for _, x in ipairs(s.acts or {}) do o[#o + 1] = { name = x[1], use = x[2] } end
				return o
			end,
			awaken = function() return false end,
			unawaken = function() end,
			powers = function(on) conch("InfBullets", { LP.UserId, on == true }) if on then conch("Heal", { LP.UserId }) end end,
			dummy = function() conch("SpawnEntity", { "MediumDummy" }) end,
			noPlace = true,
			-- (first-person: you face where the camera looks - it's turned onto the dummy, or away for a miss)
			aim = function(dr, miss, look)
				if miss then
					local mr = myRoot()
					local away = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1)
					aim(((mr and mr.Position) or dr.Position) + away * 40 + Vector3.new(0, 1.5, 0))
				else
					local hd = dr.Parent and dr.Parent:FindFirstChild("Head")
					aim(hd or dr)
				end
			end,
		}
	end
	-- (3.25) JSDD: SwitchCharacter (name, its icon), your attacks as the server gave them (CreateAttack: name, key...)
	-- used through your Remotes.Combat.AttackInput (pressed, then let go), "Ultimate" (G) for the awakening, its
	-- commands (Remotes.Commands.Send: "Set Cooldowns" off, "Infinite Ultimate" / "Give Ultimate", "Spawn Dummy")
	do
		local function rmt(...)
			local x = REP:FindFirstChild("Remotes")
			for _, n in { ... } do x = x and x:FindFirstChild(n) end
			return x
		end
		local function cmd(name, params)
			local s = rmt("Commands", "Send")
			if not s then return false end
			pcall(function() s:FireServer(name, LP, params or {}) end)
			return true
		end
		local function input(name, on)
			local pr = LP:FindFirstChild("Remotes")
			local ai = pr and pr:FindFirstChild("Combat") and pr.Combat:FindFirstChild("AttackInput")
			if not ai then return false end
			pcall(function() ai:FireServer(name, on, {}) end)
			return true
		end
		local KEYS = { One = 1, Two = 2, Three = 3, Four = 4, Five = 5, Six = 6 }
		local SKIP = { M1 = true, Dash = true, Block = true, Ultimate = true, Evasive = true, FrontDash = true, BackDash = true,
			SideDash = true, Emote = true, Jump = true, Downslam = true, Uppercut = true }
		local function hotbar()
			local o = {}
			for nm, a in pairs(X.jsddAttacks) do
				local k = a.key
				local idx = nil
				if typeof(k) == "EnumItem" then idx = KEYS[k.Name] elseif type(k) == "string" then idx = KEYS[k] or tonumber(k) end
				if idx and not SKIP[nm] then o[#o + 1] = { name = nm, i = idx } end
			end
			table.sort(o, function(a, b) return a.i < b.i end)
			return o
		end
		local function charName()
			local v = nil
			pcall(function() v = LP:GetAttribute("Character") or LP:GetAttribute("CurrentCharacter") end)
			return v
		end
		AD.JSDD = {
			name = "JSDD",
			ok = function() return rmt("Combat", "SwitchCharacter") ~= nil and rmt("Replication", "Reliable") ~= nil end,
			sets = function()
				local list = {}
				local ok, cfg = pcall(function() return require(REP.Modules.Shared.GlobalConfig) end)
				if ok and type(cfg) == "table" and type(cfg.CharacterInfo) == "table" then
					for k, v in pairs(cfg.CharacterInfo) do
						if type(v) == "table" then
							list[#list + 1] = { key = k, name = v.TranslatedName or k, icon = v.IconId, base = { "(hotbar)" }, ult = { "(awakening hotbar)" }, order = 99 }
						end
					end
					table.sort(list, function(a, b) return a.key < b.key end)
				end
				return list
			end,
			switch = function(s)
				local r = rmt("Combat", "SwitchCharacter")
				if not r then return false end
				s._base = nil
				pcall(function() r:FireServer(s.key, s.icon) end)
				return true
			end,
			ready = function(s)
				local cn = charName()
				if cn ~= nil and cn ~= s.key then return false end
				return #hotbar() > 0
			end,
			awakened = function(s)
				if not s._base then return false end
				for _, h in hotbar() do if not s._base[h.name] then return true end end
				return false
			end,
			moves = function(s, ult)
				local list = hotbar()
				if not ult then
					s._base = {}
					for _, h in list do s._base[h.name] = true end
				else
					local new = {}
					for _, h in list do if not (s._base and s._base[h.name]) then new[#new + 1] = h end end
					if #new > 0 then list = new end
				end
				local o = {}
				for _, h in list do
					local mv = h.name
					o[#o + 1] = { name = mv, use = function()
						-- (its aim: at the dummy - the game's FakeMouse position first, as a key press does)
						pcall(function()
							local fm = rmt("Combat", "FakeMouse", "UpdatePosition")
							local tgt = X.jsddTarget
							if fm and tgt then fm:FireServer(tgt.CFrame) end
						end)
						if not input(mv, true) then return false end
						task.wait(0.12)
						input(mv, false)
						return true
					end }
				end
				return o
			end,
			awaken = function(s, powers)
				if powers then cmd("Give Ultimate", {}) task.wait(0.4) end
				input("Ultimate", true)
				task.wait(0.12)
				input("Ultimate", false)
				return true
			end,
			unawaken = function(s, powers) end,
			powers = function(on)
				cmd("Set Cooldowns", { Value = not on })
				cmd("Set Client Cooldowns", { Value = not on })
				cmd("Infinite Ultimate", { Value = on })
			end,
			dummy = function() cmd("Spawn Dummy", {}) end,
			-- (the dummy it's about to be used on - its aimed moves' FakeMouse)
			aim = function(dr, miss, look)
				X.jsddTarget = (not miss) and dr and dr.CFrame or nil
			end,
		}
	end
	-- (3.36) AUT: no stand switching from here (stands are items) - your current stand's moves, each pressed through the
	-- game's own MoveInputController (Input(key, "Began") then "Ended"), aimed at the dummy you stand by
	do
		local SKIPK = { LMB = true, X = true, C = true, P = true, ["Alt-N"] = true }
		local SKIPN = { Block = true, Dash = true, Pose = true, Quote = true, ["Quote V2"] = true, Emote = true }
		local function mic()
			if X.autMIC then return X.autMIC end
			local ok, M = pcall(function() return require(REP.ClientControllers.MoveInputController) end)
			if ok and type(M) == "table" then X.autMIC = M return M end
			return nil
		end
		local function ability()
			local v = nil
			pcall(function() v = LP.Data.Ability:GetAttribute("AbilityName") or LP.Data.Ability.Value end)
			return v
		end
		AD.AUT = {
			name = "AUT",
			ok = function()
				local rmods = REP:FindFirstChild("ReplicatedModules")
				return rmods ~= nil and rmods:FindFirstChild("EffectsHandler") ~= nil and workspace:FindFirstChild("Living") ~= nil
			end,
			sets = function()
				local a = ability()
				if not a then return {} end
				return { { key = tostring(a), name = tostring(a) .. " (yours)", base = { "(its moves)" }, ult = {}, order = 1 } }
			end,
			switch = function(s) return ability() ~= nil end,
			ready = function(s) return mic() ~= nil and LP.Character ~= nil end,
			awakened = function() return false end,
			moves = function(s, ult)
				if ult then return {} end
				local M = mic()
				if not M then return {} end
				local list = {}
				pcall(function()
					for nm, info in M:GetEquippedMoves() do
						local k = type(info) == "table" and info.Keybind or nil
						if type(k) == "string" and not SKIPK[k] and not SKIPN[nm] then list[#list + 1] = { name = nm, key = k } end
					end
				end)
				if #list == 0 then
					pcall(function()
						local ms = M:GetMoveset()
						for k, nm in pairs(ms and ms.Moves or {}) do
							if type(k) == "string" and type(nm) == "string" and not SKIPK[k] and not SKIPN[nm] and not string.find(k, "^END%-") then
								list[#list + 1] = { name = nm, key = k }
							end
						end
					end)
				end
				table.sort(list, function(a, b) return a.key < b.key end)
				local o = {}
				for _, h in list do
					o[#o + 1] = { name = h.name .. " [" .. h.key .. "]", use = function()
						local okI = pcall(function() M:Input(h.key, "Began") end)
						if not okI then return false end
						task.wait(0.12)
						pcall(function() M:Input(h.key, "Ended") end)
						return true
					end }
				end
				return o
			end,
			awaken = function() return false end,
			unawaken = function() end,
			powers = function() end,
			dummy = function() end,
		}
	end
	-- (3.36) DCYF: each counter equipped (Events.SetCounter - the Counters menu's own names), then a swing (your M1 - the
	-- game's own click, through VirtualInputManager) for someone to hit you into: its cutscene plays when it lands
	do
		local COUNTERS = { "base", "swordsman", "saiyan", "saiyan2", "ui", "ui2", "ice", "sukuna", "yuji", "yuji2", "godslap", "chosenone",
			"music", "toji2", "anniversary", "halloween", "kuze", "demolish", "chop", "death", "jason", "punish", "sonic", "von", "sandevistan",
			"gojo", "rochas", "jun", "mahito", "nanami", "gon", "jotaro", "toji", "metalbat", "monstergarou", "okarun", "iida", "iida2",
			"chainsaw", "naoya", "atomic", "clonejumping", "blitz", "bloodmoon", "mob", "suiryu", "jojo", "savage", "jinx", "black",
			"plusultra", "dream", "shinji", "minos", "inosuke", "liukang", "lb", "adminog", "admin" }
		local function click()
			local ok = pcall(function()
				local vim = game:GetService("VirtualInputManager")
				local cam = workspace.CurrentCamera
				local x, y = cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2
				vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
				task.wait(0.05)
				vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
			end)
			return ok
		end
		AD.DCYF = {
			name = "DCYF",
			ok = function()
				local ev = REP:FindFirstChild("Events")
				return ev ~= nil and ev:FindFirstChild("SetCounter") ~= nil and REP:FindFirstChild("Cutscenes") ~= nil
			end,
			sets = function()
				local o = {}
				for i, k in COUNTERS do o[#o + 1] = { key = k, name = k, base = { "Counter" }, ult = {}, order = i } end
				return o
			end,
			switch = function(s)
				local ev = REP:FindFirstChild("Events")
				local sc = ev and ev:FindFirstChild("SetCounter")
				if not sc then return false end
				pcall(function() sc:FireServer(s.key) end)
				return true
			end,
			ready = function() return LP.Character ~= nil end,
			awakened = function() return false end,
			moves = function(s, ult)
				if ult then return {} end
				return { { name = "Counter (" .. s.key .. ")", use = function() return click() end } }
			end,
			awaken = function() return false end,
			unawaken = function() end,
			powers = function() end,
			dummy = function() end,
		}
	end
	-- (3.27) Nightbound: no characters / skill hotbar to drive - record by hand (F6, or F7 to arm)
	AD.NB = {
		name = "Nightbound",
		ok = function() return REP:FindFirstChild("GunStorage") ~= nil and REP:FindFirstChild("MeleeStorage") ~= nil end,
		sets = function() return {} end,
		switch = function() return false end,
		ready = function() return false end,
		awakened = function() return false end,
		moves = function() return {} end,
		awaken = function() return false end,
		unawaken = function() end,
		powers = function() end,
		dummy = function() end,
	}
	local function pick()
		if GAME.name == "NB" then return AD.NB end
		if GAME.name == "AUT" then return AD.AUT end
		if GAME.name == "DCYF" then return AD.DCYF end
		if GAME.name == "JSDD" then return AD.JSDD end
		if GAME.name == "ZBG" then return AD.ZBG end
		if GAME.name == "RED" then return AD.RED end
		if GAME.name == "Strike" then return AD.Strike end
		if GAME.name == "Chaos" then return AD.Chaos end
		if GAME.name == "Kage" then return AD.Kage end
		if GAME.name == "TSB" then return AD.TSB end
		for _, k in { "TSB", "Strike", "Kage", "Chaos", "ZBG", "RED", "JSDD" } do
			local ok, yes = pcall(AD[k].ok)
			if ok and yes then return AD[k] end
		end
		return AD.TSB
	end
	local G = pick()
	local SETS = {}
	pcall(function() SETS = G.sets() end)
	if #SETS == 0 and G == AD.TSB then SETS = FALLBACK end
	-- ui
	local status = lbl("AUTO · " .. G.name, { Size = UDim2.new(1, 0, 0, 22), Font = FB, TextSize = 16, Parent = pg })
	local hint = lbl("Tick characters, stand somewhere open in your private server, Start. Each move is used on a dummy and recorded on its own.",
		{ Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 28), TextSize = 10, TextColor3 = T.Sub, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = pg })
	-- (3.22)
	if G == AD.RED then
		hint.Text = "RED: stand next to a dummy yourself (you aren't moved), Start. Each action is pressed on your keys (Settings → RED keys) with the camera on the dummy."
	elseif G == AD.ZBG then
		hint.Text = "ZBG: tick characters, Start. Each hotbar move is used on a dummy; the awakening's new moves after it."
	elseif G == AD.NB then
		hint.Text = "Nightbound: no Auto here (no characters / skill hotbar to drive). Record by hand: F6 to start / stop, or F7 to arm (starts on your first shot / swing)."
	elseif G == AD.AUT then
		hint.Text = "AUT: your current stand only (stands are items - switch it yourself). Stand by a dummy / NPC, Start: each move is pressed on its key."
	elseif G == AD.DCYF then
		hint.Text = "DCYF: tick counters, Start. Each is equipped and you swing - have someone (a friend / an attacking NPC) hit you into it; its cutscene is recorded."
	elseif G == AD.JSDD then
		hint.Text = "JSDD: tick characters, Start (your private server - its commands need PS+). Each hotbar move is used on a dummy; the awakening's after it."
	end
	local cw = math.floor((W - 20 - 15) / 4)
	local rowsN = math.ceil(#SETS / 4)
	local grid = mk("Frame", { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, rowsN * 26 + (rowsN - 1) * 5), BackgroundTransparency = 1, Parent = pg },
		{ mk("UIGridLayout", { CellSize = UDim2.fromOffset(cw, 26), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local cbtn = {}
	local function paint()
		for k, b in pairs(cbtn) do
			local on = A.sel[k]
			b.BackgroundColor3 = on and T.Acc or T.Pan2
			b.TextColor3 = on and Color3.new(1, 1, 1) or T.Text
		end
	end
	for i, s in ipairs(SETS) do
		cbtn[s.key] = btn(s.key, { LayoutOrder = i, TextSize = 10, Parent = grid }, function()
			A.sel[s.key] = not A.sel[s.key] or nil
			paint()
		end)
	end
	local y = 52 + rowsN * 26 + (rowsN - 1) * 5 + 6
	local row = mk("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	local bMiss, bVip
	local function paintOpts()
		bMiss.Text = (A.miss and "☑" or "☐") .. " Hit + miss"
		bVip.Text = (A.vip and "☑" or "☐") .. " Server powers"
	end
	bMiss = btn("", { Size = UDim2.fromOffset(math.floor(cw * 0.9), 26), LayoutOrder = 1, TextSize = 10, Parent = row }, function() A.miss = not A.miss paintOpts() end)
	bVip = btn("", { Size = UDim2.fromOffset(math.floor(cw * 0.9), 26), LayoutOrder = 2, TextSize = 10, Parent = row }, function() A.vip = not A.vip paintOpts() end)
	paintOpts()
	local bAll = btn("All", { Size = UDim2.fromOffset(math.floor(cw * 0.45), 26), LayoutOrder = 3, TextSize = 10, Parent = row }, function()
		local any = next(A.sel) ~= nil
		A.sel = {}
		if not any then for _, s in ipairs(SETS) do A.sel[s.key] = true end end
		paint()
	end)
	local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, y + 60), Size = UDim2.new(1, 0, 1, -(y + 60)), BackgroundColor3 = T.Pan,
		ScrollBarThickness = 4, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = pg },
		{ cor(8), pd(6), vl(2) })
	local lines = {}
	local function draw()
		local t = {}
		if A.on then t[#t + 1] = string.format("● %s   (%d / %d)", A.cur or "starting", A.done, A.total) end
		for k = #A.notes, math.max(1, #A.notes - 60), -1 do t[#t + 1] = A.notes[k] end
		if #t == 0 then t[1] = "nothing yet" end
		for i, s in ipairs(t) do
			local l = lines[i]
			if not l then
				l = lbl("", { Size = UDim2.new(1, 0, 0, 13), TextSize = 10, Font = FM, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = i, Parent = list })
				lines[i] = l
			end
			l.Text = s
			l.Visible = true
		end
		for i = #t + 1, #lines do lines[i].Visible = false end
	end
	local function note(s) A.notes[#A.notes + 1] = os.date("%H:%M:%S ") .. s draw() end
	local function setStatus(s, col) status.Text = s status.TextColor3 = col or T.Text draw() end

	-- the game
	local LIVE = { "Live", "Living", "Characters", "Entities", "NPCs", "Npcs", "Dummies" }
	local function isDummy(m)
		if not m:IsA("Model") or P:GetPlayerFromCharacter(m) or m == me() then return false end
		local h = m:FindFirstChildOfClass("Humanoid")
		local r = m:FindFirstChild("HumanoidRootPart")
		return h ~= nil and r ~= nil and h.Health > 0
	end
	local function dummy()
		local my = myRoot()
		local best, bd = nil, math.huge
		local function scan(f)
			for _, m in f:GetChildren() do
				if isDummy(m) then
					local d = my and (m.HumanoidRootPart.Position - my.Position).Magnitude or 0
					if d < bd then best, bd = m, d end
				end
			end
		end
		for _, n in LIVE do local f = workspace:FindFirstChild(n) if f then scan(f) end end
		scan(workspace)
		return best, bd
	end
	local function ensureDummy()
		local d, dist = dummy()
		if d and dist < 150 then return d end
		if A.vip then
			pcall(G.dummy)
			local t = now()
			repeat task.wait(0.25) d, dist = dummy() until (d and dist < 150) or now() - t > 5 or not A.on
			if d and dist < 150 then return d end
		end
		setStatus("no dummy near you - spawn one", T.Arm)
		local t = now()
		repeat task.wait(0.5) d, dist = dummy() until (d and dist < 150) or not A.on or now() - t > 120
		return d
	end
	local function place(d, miss)
		local c = me()
		local r = myRoot()
		local dr = d and d:FindFirstChild("HumanoidRootPart")
		if not (c and r and dr) then return end
		local look = dr.CFrame.LookVector * Vector3.new(1, 0, 1)
		look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1)
		-- (3.22: RED isn't teleported - its anti-cheat watches movement; stand by the dummy yourself, the camera is turned)
		if G.noPlace then
			if G.aim then pcall(G.aim, dr, miss, (dr.Position - r.Position) * Vector3.new(-1, 0, -1)) end
			return
		end
		local pos = dr.Position + look * (miss and 30 or 4)
		local face = miss and (pos + look * 10) or dr.Position
		c:PivotTo(CFrame.lookAt(pos, Vector3.new(face.X, pos.Y, face.Z)))
		-- (3.22: first-person games face where the camera looks)
		if G.aim then pcall(G.aim, dr, miss, look) end
		pcall(function() r.AssemblyLinearVelocity = Vector3.zero r.AssemblyAngularVelocity = Vector3.zero end)
	end
	local BUSY = { Freeze = true, Stun = true, Stunned = true, DoingEmote = true, KillEmoteInProgress = true }
	-- (free = no attack of yours playing and nothing holding you; a ragdoll / slow-down left over isn't waited on long)
	local function waitFree(maxT)
		local t = now()
		while A.on and now() - t < (maxT or 4) do
			local c = me()
			local busy = not (c and c:FindFirstChild("HumanoidRootPart"))
			if not busy then
				for _, k in c:GetChildren() do if BUSY[k.Name] then busy = true break end end
			end
			if not busy then
				local h = c:FindFirstChildOfClass("Humanoid")
				local an = h and h:FindFirstChildOfClass("Animator")
				if h and h.Health <= 0 then busy = true end
				if an then
					for _, tr in an:GetPlayingAnimationTracks() do
						if not tr.Looped and tr.Priority.Value >= Enum.AnimationPriority.Action.Value and tr.Speed > 0 then busy = true break end
					end
				end
			end
			if not busy then return true end
			task.wait(0.1)
		end
		return false
	end
	local function waitWritten(maxT)
		local t = now()
		while X.finishing and now() - t < (maxT or 15) do task.wait(0.05) end
	end
	local function recordOne(ch, move, variant, fire)
		A.cur = ch.key .. " / " .. move .. " · " .. variant
		setStatus("● " .. A.cur, T.Rec)
		local label = A.cur
		if Rec.state == "recording" then stopRec("manual") end
		waitWritten()
		X.focus = { kind = "auto", auto = { char = ch.key, move = move, variant = variant }, label = label }
		if UI.nameBox then UI.nameBox.Text = label end
		X.setName = label
		arm()
		startRec("auto " .. move)
		X.meAt = now()
		local ok, res = pcall(fire)
		if not ok then note("! " .. label .. ": " .. tostring(res)) end
		if ok and res == false then note(label .. ": couldn't be used (not on your hotbar?)") end
		local t = now()
		pcall(function()
			while A.on and Rec.state == "recording" and now() - t < 45 do task.wait(0.1) end
		end)
		if Rec.state == "recording" then stopRec("done") end
		X.focus = nil
		A.done = A.done + 1
		draw()
	end
	local function exportChar(ch)
		waitWritten(30)
		local o, n = {}, 0
		for _, r in pairs(Hist) do
			if r.focus and r.focus.auto and r.focus.auto.char == ch.key and not r.autoSaved then
				r.autoSaved = true
				n = n + 1
				local ok, s = X.outOf(r, "moveTable")
				s = ok and s or "-- failed"
				o[#o + 1] = (r.label or r.name) .. ":"
				o[#o + 1] = ""
				o[#o + 1] = Self.zip(s) or s
				o[#o + 1] = ""
			end
		end
		if n == 0 then note(ch.key .. ": nothing recorded") return end
		local txt = table.concat(o, "\n")
		A.texts[ch.key] = (A.texts[ch.key] and (A.texts[ch.key] .. "\n") or "") .. txt
		local fname = "MoveLogger_auto_" .. string.gsub(G.name .. "_" .. ch.key, "[^%w_%-]", "") .. ".txt"
		local saved = typeof(writefile) == "function" and pcall(writefile, fname, A.texts[ch.key])
		note(string.format("%s: %d recording(s)%s", ch.key, n, saved and (" saved to " .. fname) or " (no writefile: use Copy all)"))
	end
	local function doMoves(ch, list)
		for _, m in ipairs(list) do
			if not A.on then return end
			local variants = A.miss and { "hit", "miss" } or { "hit" }
			for vi, variant in ipairs(variants) do
				if not A.on then return end
				-- (the miss right after the hit: only you have to be free - not the dummy)
				waitFree(vi == 1 and 4 or 2.5)
				local d = ensureDummy()
				if not A.on then return end
				if d then place(d, variant == "miss") end
				task.wait(0.2)
				recordOne(ch, m.name, variant, m.use)
				task.wait(A.vip and 0.25 or 1.5)
			end
		end
	end
	local function runChar(ch)
		setStatus(ch.key .. ": switching", T.Arm)
		waitFree(6)
		pcall(G.switch, ch)
		local t = now()
		repeat task.wait(0.3) until not A.on or (select(2, pcall(G.ready, ch)) == true) or now() - t > 20
		if not A.on then return end
		if select(2, pcall(G.ready, ch)) ~= true then note(ch.key .. ": couldn't switch to it (locked?) - skipped") return end
		task.wait(1)
		local okm, base = pcall(G.moves, ch, false)
		if okm and base then doMoves(ch, base) end
		if #ch.ult > 0 and A.on then
			waitFree(6)
			local d = ensureDummy()
			if d then place(d, false) end
			task.wait(0.3)
			if A.vip or G == AD.Strike or G == AD.Chaos or G == AD.Kage or G == AD.ZBG then
				recordOne(ch, "Awakening", "activate", function() return G.awaken(ch, A.vip) end)
			end
			if not (select(2, pcall(G.awakened, ch)) == true) then
				setStatus(ch.key .. ": fill your meter and awaken - it goes on from there", T.Arm)
			end
			local t2 = now()
			repeat task.wait(0.3) until not A.on or (select(2, pcall(G.awakened, ch)) == true) or now() - t2 > (A.vip and 25 or 180)
			if A.on and not (select(2, pcall(G.awakened, ch)) == true) then
				note(ch.key .. ": no awakening moves showed up - its ultimate skipped")
			else
				task.wait(0.6)
				local oku, ult = pcall(G.moves, ch, true)
				if oku and ult then doMoves(ch, ult) end
			end
			pcall(G.unawaken, ch, A.vip)
			task.wait(0.8)
		end
		exportChar(ch)
	end
	local savedAutoArm = nil
	local function stopAuto(why)
		if not A.on then return end
		A.on = false
		if savedAutoArm ~= nil then C.AutoArm = savedAutoArm savedAutoArm = nil end
		X.focus = nil
		task.delay(0.5, function() if not A.on then X.plainRec() end end)
		if Rec.state == "recording" then stopRec("manual") elseif Rec.state == "armed" then setState("idle") end
		if A.vip then pcall(G.powers, false) end
		A.cur = nil
		setStatus("AUTO · " .. G.name .. " · " .. (why or "stopped"), T.Text)
		note(why or "stopped")
	end
	btn("▶ Start", { Size = UDim2.fromOffset(math.floor(cw * 0.6), 26), LayoutOrder = 4, TextSize = 10, BackgroundColor3 = Color3.fromRGB(28, 48, 32), Parent = row }, function()
		if A.on then return toast("already running") end
		local okg, isG = pcall(G.ok)
		if not (okg and isG) then return toast("this game isn't one the Auto tab knows (Myotherbg / Strike / Chaos / Kage / ZBG / RED)") end
		local todo = {}
		for _, s in ipairs(SETS) do if A.sel[s.key] then todo[#todo + 1] = s end end
		if #todo == 0 then return toast("tick at least one character") end
		A.on, A.done, A.total = true, 0, 0
		for _, s in ipairs(todo) do A.total = A.total + (#s.base + #s.ult) * (A.miss and 2 or 1) + (#s.ult > 0 and A.vip and 1 or 0) end
		savedAutoArm = C.AutoArm
		C.AutoArm = false
		task.spawn(function()
			if A.vip then
				pcall(G.powers, true)
				task.wait(0.5)
			end
			local okr, errr = pcall(function()
				for _, ch in ipairs(todo) do
					if not A.on then break end
					local ok, err = pcall(runChar, ch)
					if not ok then note("! " .. ch.key .. ": " .. tostring(err)) end
				end
			end)
			if not okr then note("! " .. tostring(errr)) end
			if A.on then stopAuto(okr and "done - every character saved (MoveLogger_auto_*.txt), or Copy all" or "stopped (error)") end
		end)
	end)
	btn("■ Stop", { Size = UDim2.fromOffset(math.floor(cw * 0.5), 26), LayoutOrder = 5, TextSize = 10, Parent = row }, function() stopAuto("stopped") end)
	local row2 = mk("Frame", { Position = UDim2.fromOffset(0, y + 30), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	btn("Copy all", { Size = UDim2.fromOffset(cw, 26), LayoutOrder = 1, TextSize = 10, BackgroundColor3 = T.Acc, Parent = row2 }, function()
		local o = {}
		for _, s in ipairs(SETS) do if A.texts[s.key] then o[#o + 1] = "==== " .. s.key .. " ====\n" .. A.texts[s.key] end end
		if #o == 0 then return toast("nothing recorded yet") end
		local txt = table.concat(o, "\n\n")
		local saved = typeof(writefile) == "function" and pcall(writefile, "MoveLogger_auto_all.txt", txt)
		if typeof(setclipboard) == "function" and pcall(setclipboard, txt) then
			toast(string.format("copied (%dKB)%s", math.ceil(#txt / 1024), saved and " · saved MoveLogger_auto_all.txt" or ""))
		elseif saved then
			toast("saved MoveLogger_auto_all.txt")
		else
			toast("no clipboard / writefile")
		end
	end)
	btn("Clear log", { Size = UDim2.fromOffset(math.floor(cw * 0.6), 26), LayoutOrder = 2, TextSize = 10, Parent = row2 }, function() A.notes = {} draw() end)
	UI.refreshAuto = draw
	X.autoOn = function() return A.on end
	draw()
end)

---------------------------------------------------------------------------------------------------
local fmtKey, prevBox, prevHead, rows = "moveTable", nil, nil, {}
local PAGE, pIdx, full = 16000, 1, ""
local function page()
	local tot = math.max(1, math.ceil(#full / PAGE))
	pIdx = math.clamp(pIdx, 1, tot)
	local a = (pIdx - 1) * PAGE + 1
	if prevBox then prevBox.Text = string.sub(full, a, a + PAGE - 1) end
	if prevHead then prevHead.Text = string.format("%s · %d/%d", fmtKey, pIdx, tot) end
end
-- (3.16) a block's text is built a few ms a frame (X.build) and kept - showing / copying it again is instant
X.outCache = setmetatable({}, { __mode = "k" })
function X.outOf(r, f)
	local ck = X.outCache[r]
	if not ck then ck = {} X.outCache[r] = ck end
	local key = f .. "|" .. tostring(r.label) .. "|" .. tostring(r.name)
	if ck[key] then return true, ck[key] end
	local ok, s = X.build(Out[f] or Out.moveTable, r)
	if ok then ck[key] = s end
	return ok, s
end
local renderTok = 0
local function render(r, f)
	renderTok = renderTok + 1
	local tok = renderTok
	local ck = X.outCache[r]
	local key = f .. "|" .. tostring(r.label) .. "|" .. tostring(r.name)
	if not (ck and ck[key]) then
		full = "building " .. f .. " of #" .. tostring(r.index) .. "…"
		pIdx = 1
		page()
	end
	task.spawn(function()
		local ok, s = X.outOf(r, f)
		if tok ~= renderTok then return end
		full = ok and s or ("failed: " .. tostring(s))
		pIdx = 1
		page()
	end)
end
local function copyMove(r, f, quiet)
	task.spawn(function()
		local ok, s = X.outOf(r, f)
		if not ok then return toast("failed: " .. tostring(s)) end
		copyText(s, f .. " of #" .. r.index, (not quiet) and prevBox or nil)
	end)
end

sec("moves page", function()
	local pg = pages.Moves
	local head = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	local search = mk("TextBox", { Size = UDim2.new(1, -90, 0, 24), BackgroundColor3 = T.Pan, PlaceholderText = "filter",
		PlaceholderColor3 = T.Sub, Text = "", TextColor3 = T.Text, Font = F, TextSize = 11, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = head },
		{ cor(7), strk(), mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
	-- (3.2) the ticked moves (or all of them) as one .txt: "name:" then its compressed block, for each
	local function export()
		if #Hist == 0 then return toast("nothing to copy") end
		local pick = {}
		for _, r in pairs(Hist) do if r.sel then pick[#pick + 1] = r end end
		if #pick == 0 then pick = Hist end
		local o = {}
		toast("building " .. #pick .. " block(s)…")
		for _, r in pairs(pick) do
			local ok, s = X.outOf(r, "moveTable")
			s = ok and s or "-- failed"
			o[#o + 1] = (r.label or r.name) .. ":"
			o[#o + 1] = ""
			o[#o + 1] = Self.zip(s) or s
			o[#o + 1] = ""
		end
		local txt = table.concat(o, "\n")
		local saved = false
		if typeof(writefile) == "function" then
			saved = pcall(writefile, "MoveLogger_export.txt", txt)
		end
		if typeof(setclipboard) == "function" and pcall(setclipboard, txt) then
			toast(string.format("copied %d move(s) as .txt (%dKB)%s", #pick, math.ceil(#txt / 1024), saved and " · also saved MoveLogger_export.txt" or ""))
		elseif saved then
			toast("saved MoveLogger_export.txt (" .. #pick .. " moves)")
		else
			toast("no clipboard")
		end
	end
	btn("All", { Size = UDim2.fromOffset(32, 24), TextSize = 10, Parent = head }, function()
		local any = false
		for _, r in pairs(Hist) do if not r.sel then any = true break end end
		for _, r in pairs(Hist) do r.sel = any end
		if UI.refreshMoves then UI.refreshMoves() end
	end)
	btn(".txt", { Size = UDim2.fromOffset(38, 24), TextSize = 10, BackgroundColor3 = T.Acc, Parent = head }, export)
	local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 1, -232), BackgroundColor3 = T.Pan, ScrollBarThickness = 4,
		ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = pg }, { cor(8), pd(5), vl(4) })
	local wrap = mk("Frame", { Position = UDim2.new(0, 0, 1, -160), Size = UDim2.new(1, 0, 0, 160), BackgroundTransparency = 1, Parent = pg })
	local pbar = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Parent = wrap }, { hl(4) })
	prevHead = lbl("pick a block", { Size = UDim2.new(1, -120, 0, 22), TextSize = 10, TextColor3 = T.Sub, Parent = pbar })
	btn("‹", { Size = UDim2.fromOffset(24, 22), Parent = pbar }, function() pIdx = pIdx - 1 page() end)
	btn("›", { Size = UDim2.fromOffset(24, 22), Parent = pbar }, function() pIdx = pIdx + 1 page() end)
	btn("Copy", { Size = UDim2.fromOffset(46, 22), BackgroundColor3 = T.Acc, Parent = pbar }, function()
		if Hist[Sel] then copyMove(Hist[Sel], fmtKey) end
	end)
	local scroller = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 1, -26), BackgroundColor3 = T.Pan, ScrollBarThickness = 5,
		ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.XY, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = wrap }, { cor(8), strk() })
	prevBox = mk("TextBox", { Size = UDim2.new(1, -10, 0, 0), Position = UDim2.fromOffset(5, 5), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1,
		Text = "", TextColor3 = T.Text, Font = FM, TextSize = 11, MultiLine = true, ClearTextOnFocus = false, TextEditable = true, TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = scroller })
	local function refresh()
		for _, r in pairs(rows) do r:Destroy() end
		table.clear(rows)
		tbtns.Moves.Text = "Moves (" .. #Hist .. ")"
		local q = string.lower(search.Text)
		local n = 0
		for i = #Hist, 1, -1 do
			local r = Hist[i]
			if q == "" or string.find(string.lower(r.label or r.name), q, 1, true) or table.find(r.victims, q) then
				n = n + 1
				local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = i == Sel and T.Pan2 or T.Pan, LayoutOrder = n, Parent = list },
					{ cor(7), strk(i == Sel and T.Acc or T.Stroke) })
				-- (3.2: tick it for the .txt; tap the name to rename it)
				btn(r.sel and "☑" or "☐", { Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(18, 18), TextSize = 12, Parent = card }, function()
					r.sel = not r.sel
					refresh()
				end)
				lbl("#" .. r.index, { Position = UDim2.fromOffset(25, 3), Size = UDim2.fromOffset(26, 16), TextSize = 10, TextColor3 = T.Sub, Parent = card })
				local nameBox = mk("TextBox", { Position = UDim2.fromOffset(52, 2), Size = UDim2.new(1, -58, 0, 18), BackgroundColor3 = T.Pan2,
					Text = r.label or r.name, TextColor3 = T.Text, Font = FB, TextSize = 11, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }, { cor(4), mk("UIPadding", { PaddingLeft = UDim.new(0, 4) }) })
				nameBox.FocusLost:Connect(g(function()
					local t = string.gsub(nameBox.Text, "^%s+", "")
					t = string.gsub(t, "%s+$", "")
					r.label = t ~= "" and t or nil
					nameBox.Text = r.label or r.name
				end))
				lbl(string.format("%ss · %d events · %d victim(s)", fn(r.duration, 2), #r.events, #r.victims), { Position = UDim2.fromOffset(7, 19),
					Size = UDim2.new(1, -14, 0, 12), TextSize = 9, TextColor3 = T.Sub, Parent = card })
				local br = mk("Frame", { Position = UDim2.fromOffset(7, 32), Size = UDim2.new(1, -14, 0, 14), BackgroundTransparency = 1, Parent = card }, { hl(3) })
				local o = 0
				for _, f in { { "Table", "moveTable" }, { "Combat", "combat" }, { "Replay", "replay" }, { "Summ", "summary" }, { "Time", "timeline" } } do
					o = o + 1
					btn(f[1], { Size = UDim2.fromOffset(44, 14), TextSize = 8, LayoutOrder = o, Parent = br }, function()
						Sel = i
						fmtKey = f[2]
						X.shown, X.shownF = r, f[2]
						render(r, f[2])
						refresh()
					end)
				end
				btn("copy", { Size = UDim2.fromOffset(44, 14), TextSize = 8, BackgroundColor3 = T.Acc, LayoutOrder = 6, Parent = br }, function() copyMove(r, fmtKey) end)
				rows[#rows + 1] = card
			end
		end
		if n == 0 then
			rows[#rows + 1] = lbl(#Hist == 0 and "no moves yet — record one on the Record tab" or "nothing matches", { Size = UDim2.new(1, 0, 0, 36),
				TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Center, Parent = list })
		end
		local r = Hist[Sel]
		if r then
			prevHead.Text = "#" .. r.index .. " " .. r.name .. " · " .. fmtKey
			if X.shown ~= r or X.shownF ~= fmtKey then
				X.shown, X.shownF = r, fmtKey
				render(r, fmtKey)
			end
		else
			X.shown = nil
			prevHead.Text = "pick a block"
			full = "No move blocks yet.\n\nRecord tab → Arm, then do a move."
			pIdx = 1
			page()
		end
	end
	-- (3.16: the list redone once typing pauses - not on every letter)
	local sTok = 0
	search:GetPropertyChangedSignal("Text"):Connect(function()
		sTok = sTok + 1
		local tok = sTok
		task.delay(0.25, function() if tok == sTok then g(refresh)() end end)
	end)
	UI.refreshMoves = refresh
end)

---------------------------------------------------------------------------------------------------
-- (3.17) UI tab: record the UI that pops up
sec("ui page", function()
	local pg = pages.UI
	local status = lbl("UI", { Size = UDim2.new(1, 0, 0, 22), Font = FB, TextSize = 16, Parent = pg })
	local hint = lbl("Record, then make the UI appear (open a menu, use a move with a cutscene / popup...). Stop when it's gone.", { Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 28), TextSize = 10, TextColor3 = T.Sub, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = pg })
	local cw = math.floor((W - 20 - 15) / 4)
	local row = mk("Frame", { Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = pg }, { hl(5) })
	local recB = btn("● Record UI", { Size = UDim2.fromOffset(cw, 28), LayoutOrder = 1, BackgroundColor3 = Color3.fromRGB(60, 28, 34), Parent = row }, function()
		if X.ui.on then X.uiStop() else X.uiStart("manual") end
	end)
	recB.TextColor3 = T.Rec
	local sel = 0
	local function cur() return X.ui.hist[sel] or X.ui.hist[#X.ui.hist] end
	btn("Copy", { Size = UDim2.fromOffset(cw, 28), LayoutOrder = 2, BackgroundColor3 = T.Acc, Parent = row }, function()
		local r = cur()
		if not r then return toast("no UI recordings yet") end
		task.spawn(function()
			local ok, s = X.build(Out.ui, r)
			if not ok then return toast("failed: " .. tostring(s)) end
			copyText(s, "UI recording #" .. r.index, nil)
		end)
	end)
	btn("Export .txt", { Size = UDim2.fromOffset(cw, 28), LayoutOrder = 3, BackgroundColor3 = T.Acc, Parent = row }, function()
		if #X.ui.hist == 0 then return toast("no UI recordings yet") end
		task.spawn(function()
			local o = {}
			for _, r in ipairs(X.ui.hist) do
				local ok, s = X.build(Out.ui, r)
				o[#o + 1] = r.name .. ":"
				o[#o + 1] = ""
				o[#o + 1] = ok and (Self.zip(s) or s) or "-- failed"
				o[#o + 1] = ""
			end
			local txt = table.concat(o, "\n")
			local saved = typeof(writefile) == "function" and pcall(writefile, "MoveLogger_ui.txt", txt)
			if typeof(setclipboard) == "function" and pcall(setclipboard, txt) then
				toast(string.format("copied %d UI recording(s) (%dKB)%s", #X.ui.hist, math.ceil(#txt / 1024), saved and " · saved MoveLogger_ui.txt" or ""))
			elseif saved then
				toast("saved MoveLogger_ui.txt")
			else
				toast("no clipboard")
			end
		end)
	end)
	btn("Clear", { Size = UDim2.fromOffset(cw, 28), LayoutOrder = 4, Parent = row }, function()
		table.clear(X.ui.hist)
		sel = 0
		if UI.refreshUI then UI.refreshUI() end
	end)
	local nameBox = mk("TextBox", { Position = UDim2.fromOffset(0, 84), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = T.Pan, PlaceholderText = "name for the next UI recording",
		PlaceholderColor3 = T.Sub, Text = "", TextColor3 = T.Text, Font = F, TextSize = 11, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = pg },
		{ cor(7), strk(), mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
	local list = mk("ScrollingFrame", { Position = UDim2.fromOffset(0, 112), Size = UDim2.new(1, 0, 1, -112), BackgroundColor3 = T.Pan,
		ScrollBarThickness = 4, ScrollBarImageColor3 = T.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = pg },
		{ cor(8), pd(6), vl(2) })
	local lines, buf, dirty = {}, {}, false
	local function setLines(t)
		for i2, s in ipairs(t) do
			local l = lines[i2]
			if not l then
				l = mk("TextButton", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, TextSize = 10, Font = FM, TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = T.Text, LayoutOrder = i2, AutoButtonColor = false, Parent = list })
				lines[i2] = l
			end
			l.Text = s[1]
			l.TextColor3 = s[3] or T.Text
			l:SetAttribute("Pick", s[2] or 0)
			l.Visible = true
		end
		for i2 = #t + 1, #lines do lines[i2].Visible = false end
	end
	function UI.uiFeed(e)
		buf[#buf + 1] = e
		if #buf > 120 then buf = table.move(buf, #buf - 59, #buf, 1, {}) end
		dirty = true
	end
	function UI.refreshUI()
		local U = X.ui
		recB.Text = U.on and "■ Stop UI" or "● Record UI"
		if U.on then
			status.Text = string.format("● UI %.1fs · %d popup(s) · %d change(s)", os.clock() - U.t0, #U.popups, U.nchg or 0)
			status.TextColor3 = T.Rec
			local t = {}
			for k = math.max(1, #buf - 40), #buf do
				local e = buf[k]
				t[#t + 1] = { string.format("%6.2f %-8s %s  %s", e.t, e.kind, string.sub(e.path, -40), e.text or "") }
			end
			setLines(t)
		else
			status.Text = "UI · " .. #U.hist .. " recording(s)"
			status.TextColor3 = T.Text
			local t = {}
			for k = #U.hist, 1, -1 do
				local r = U.hist[k]
				local on = (sel == 0 and k == #U.hist) or sel == k
				t[#t + 1] = { string.format("%s #%d %s · %.2fs · %d popup(s) · %d change(s) · %d anim(s)", on and "▶" or " ", r.index, r.name, r.duration, #r.popups,
					r.changes or 0, #(r.anims or {})), k, on and T.Acc or T.Text }
				if on then
					for _, P in ipairs(r.popups) do
						if #t > 60 then break end
						t[#t + 1] = { string.format("     %5.2fs %-6s %s (%s) · %d change(s)", P.at, P.how, P.path, P.class, #(P.changes or {})), k, T.Sub }
					end
				end
			end
			if #t == 0 then t[1] = { "no UI recordings yet" } end
			setLines(t)
		end
	end
	-- (tap a recording to pick it for Copy)
	list.ChildAdded:Connect(function(c)
		if c:IsA("TextButton") then
			c.Activated:Connect(function()
				local k = c:GetAttribute("Pick")
				if k and k > 0 and not X.ui.on then sel = k UI.refreshUI() end
			end)
		end
	end)
	-- (the next recording's name)
	local oldStop = X.uiStop
	X.uiStop = function(name)
		local nm = name or (nameBox.Text ~= "" and nameBox.Text or nil)
		local r = oldStop(nm)
		sel = 0
		return r
	end
	task.spawn(function()
		while GENV.__MoveLogger == Self do
			task.wait(0.25)
			if pages.UI.Visible and win.Visible and (X.ui.on or dirty) then
				dirty = false
				pcall(UI.refreshUI)
			end
		end
	end)
	UI.refreshUI()
end)

---------------------------------------------------------------------------------------------------
sec("settings page", function()
	local pg = pages.Settings
	local list = mk("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = T.Stroke,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = pg }, { vl(4) })
	local o = 0
	local function row(txt)
		o = o + 1
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = T.Pan, LayoutOrder = o, Parent = list }, { cor(6) })
		lbl(txt, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -100, 1, 0), TextSize = 11, Parent = f })
		return f
	end
	local function head(txt2)
		o = o + 1
		lbl(txt2, { Size = UDim2.new(1, 0, 0, 20), Font = FB, TextSize = 12, TextColor3 = T.Acc, LayoutOrder = o, Parent = list })
	end
	local function tg(key, txt, onChange)
		local f = row(txt)
		local sw = mk("TextButton", { Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -44, 0.5, -9), BackgroundColor3 = T.Pan2, Text = "", AutoButtonColor = false, Parent = f }, { cor(9) })
		local kn = mk("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sw }, { cor(7) })
		local function paint()
			kn.Position = C[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
			sw.BackgroundColor3 = C[key] and T.Acc or T.Pan2
		end
		paint()
		sw.Activated:Connect(g(function()
			C[key] = not C[key]
			paint()
			if onChange then onChange() end
			X.saveSettings()
		end))
		X.painters = X.painters or {}
		X.painters[#X.painters + 1] = paint
	end
	local function num(key, txt, minv, maxv)
		local f = row(txt)
		local box = mk("TextBox", { Size = UDim2.fromOffset(56, 18), Position = UDim2.new(1, -64, 0.5, -9), BackgroundColor3 = T.Pan2, Text = tostring(C[key]),
			TextColor3 = T.Text, Font = F, TextSize = 10, ClearTextOnFocus = false, Parent = f }, { cor(5) })
		box.FocusLost:Connect(function()
			C[key] = math.clamp(tonumber(box.Text) or C[key], minv, maxv)
			box.Text = tostring(C[key])
			X.saveSettings()
		end)
		X.painters = X.painters or {}
		X.painters[#X.painters + 1] = function() box.Text = tostring(C[key]) end
	end
	local function txt(key, title, onSet)
		o = o + 1
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.Pan, LayoutOrder = o, Parent = list }, { cor(6) })
		lbl(title, { Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -16, 0, 14), TextSize = 10, TextColor3 = T.Sub, Parent = f })
		local box = mk("TextBox", { Position = UDim2.fromOffset(6, 18), Size = UDim2.new(1, -12, 0, 20), BackgroundColor3 = T.Pan2, Text = C[key],
			TextColor3 = T.Text, Font = F, TextSize = 10, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = f }, { cor(5) })
		box.FocusLost:Connect(function()
			C[key] = box.Text
			if onSet then onSet(box.Text) end
			X.saveSettings()
		end)
		X.painters = X.painters or {}
		X.painters[#X.painters + 1] = function() box.Text = C[key] end
	end
	head("Performance (3.16) - the defaults log everything 3.15 did")
	tg("LiveFeed", "Live event feed on the Record tab")
	num("FeedHz", "Live feed / counters: redraws a second", 1, 30)
	tg("PerfHud", "Show fps / logger work (ms) in the title bar")
	tg("HideWhileRec", "Hide the window while recording")
	tg("AutoMoves", "Open the Moves tab after a recording")
	tg("ScanSpread", "Scan for hitboxes / dummies in the background")
	num("JobMs", "Background work per frame (ms)", 0.5, 16)
	num("ExportMs", "Building / copying a block: work per frame (ms)", 1, 50)
	num("AnimPollHz", "Unannounced animation poll (per second)", 1, 60)
	num("FxSampleHz", "Effect motion samples / s (0 = every frame)", 0, 240)
	num("VelHz", "Velocity checks / s (0 = every frame)", 0, 240)
	num("ChangeHz", "Effect changes: steps kept / s per property", 1, 120)
	num("WatchMax", "Effect changes: parts watched per effect", 10, 2000)
	num("MaxChanges", "Effect changes: max per recording", 500, 100000)
	num("TreeNodes", "Builders: max instances per recording", 300, 10000)
	num("MaxEv", "Max events per recording", 500, 100000)
	num("MaxPre", "Pre-roll: max events kept while armed", 50, 5000)
	tg("SaveSettings", "Remember settings (MoveLogger_settings.json)")
	do
		o = o + 1
		btn("Reset settings to defaults", { Size = UDim2.new(1, 0, 0, 24), TextSize = 11, LayoutOrder = o, Parent = list }, function()
			for k, v in pairs(CDEF) do C[k] = v end
			rIgnore, sIgnore = lst(C.RIgnore), lst(C.SIgnore)
			for _, p in pairs(X.painters or {}) do pcall(p) end
			X.saveSettings()
			toast("settings reset")
		end)
	end
	head("UI recording (3.17)")
	tg("UIWithMoves", "Record UI during every move recording too")
	tg("UIShown", "Count UI that's shown (Visible / Enabled) as a popup")
	tg("UIViewports", "ViewportFrames: camera, models, animations")
	tg("UISounds", "UI sounds")
	num("UIWatchMax", "UI: parts watched per popup", 20, 5000)
	num("UITreeNodes", "UI: builder size per popup (instances)", 100, 20000)
	num("UIMaxChanges", "UI: max changes per recording", 1000, 200000)
	head("Recording")
	tg("Adv", "Advanced recording (startup → hit → Done)", function() if UI.refreshRecord then UI.refreshRecord() end end)
	tg("Combo", "M1 / combo breakdown (each swing, dashes)")
	tg("Inputs", "Log your keys / clicks / taps / buttons")
	tg("Weapons", "Detect + log weapons (joint, swing path, builder)")
	tg("Changes", "Log every change to effects (tweens frame by frame)")
	tg("StartOnAnim", "Start on your next action animation")
	tg("StartOnRemote", "Start on a server event about you")
	tg("StartOnFx", "Start on an effect call for you (Hero / TSB)")
	tg("Hooks", "Hook Tween/Emit calls (executor only, reload to apply)")
	tg("Templates", "Dump + clone effect asset folders")
	tg("Zip", "Always compress copies (zstd + base64); big ones always are")
	tg("AutoArm", "Re-arm after each recording")
	tg("Others", "Log everyone in the radius")
	tg("IgnoreCore", "Ignore walk / idle / run / jump")
	tg("Clone", "Clone effects to ReplicatedStorage")
	tg("Terrain", "Track Terrain effect children")
	tg("Motion", "Track effect motion")
	tg("Tags", "Track tags")
	tg("Attrs", "Track attributes")
	tg("Dummies", "Track dummies")
	tg("Vel", "Track velocity")
	tg("Touches", "Log hitbox Touched events")
	tg("RepSpy", "Spy replication remotes")
	tg("Remotes", "Log server → you remotes")
	tg("Cam", "Log camera")
	tg("Screen", "Log screen effects")
	tg("Debug", "Print handler errors")
	num("Radius", "Radius (studs)", 10, 2000)
	num("VRadius", "Victim proximity", 5, 300)
	num("Preroll", "Pre-roll (s)", 0, 3)
	num("IdleStop", "Auto-stop after idle (s)", 0.25, 15)
	num("ComboGap", "M1 chain: max gap between swings (s)", 0.3, 5)
	num("ChangeLife", "Effect changes: watch each for (s)", 1, 60)
	num("MaxLen", "Max length (s)", 2, 300)
	num("Spike", "Velocity jump threshold", 5, 500)
	num("Shake", "Shake threshold (°)", 0.05, 5)
	num("MaxClones", "Max effect clones", 10, 600)
	txt("RIgnore", "Ignore remotes containing", function(s) rIgnore = lst(s) end)
	txt("SIgnore", "Ignore sounds containing", function(s) sIgnore = lst(s) end)
	txt("RedKeys", "RED keys (Auto tab)", function() end)
	tg("RedOwn", "RED: log your own packets (wraps the game's table - re-run to apply)")
	tg("Precise", "Precise (every game): movers, bodies every frame, hitbox / ray queries, anim calls, kicks, camera, AnimClock")
	tg("NBAuto", "Nightbound: session on join (log NPCs while you play)")
	tg("NBDeep", "Nightbound: deep session too (guns, bullets, viewmodel, effects, screen, sounds, UI, world - 4 extra files)")
	tg("PWAuto", "Powder: session on join (rounds, zombies, players, weapons, world, events, UI, view, fx, buildings, grabs, others - 11 files)")
	tg("NBReturns", "Nightbound: what the server answers your asks (shop Buy / Sell, Equip...) - turn off if anything acts up")
end)

---------------------------------------------------------------------------------------------------
function UI.refreshAll()
	UI.refreshRecord()
	UI.feedFromRec(Hist[Sel])
	if pages.Moves.Visible and UI.refreshMoves then UI.refreshMoves() else tbtns.Moves.Text = "Moves (" .. #Hist .. ")" end
end
UI.onTab = function(n)
	if n == "Moves" and UI.refreshMoves then UI.refreshMoves()
	elseif n == "Record" and UI.refreshRecord then UI.refreshRecord()
	elseif n == "Combat" and UI.refreshCombat then pcall(UI.refreshCombat)
	elseif n == "UI" and UI.refreshUI then pcall(UI.refreshUI) end
end
Hooks.onEvent = function(ev) if UI.feed then UI.feed(ev) end end
Hooks.onState = function()
	if UI.refreshRecord then UI.refreshRecord() end
	if UI.refreshCombat then pcall(UI.refreshCombat) end
end
Hooks.onFinish = function(rec)
	UI.refreshAll()
	if rec and rec.focus and rec.focus.auto then
		-- (3.19: an Auto-tab recording: its run goes on by itself)
		toast((rec.label or "auto") .. " saved (#" .. Sel .. ")")
		if UI.refreshAuto then pcall(UI.refreshAuto) end
		return
	end
	if rec and rec.focus then
		-- (3.13: a Combat-tab recording: stay on that tab; Guided goes on to the next one)
		toast((rec.label or "combat") .. " saved (#" .. Sel .. ")")
		if UI.afterCombat then pcall(UI.afterCombat, rec) end
		return
	end
	if C.AutoMoves and win.Visible and not mini and not (X.autoOn and X.autoOn()) then showTab("Moves") end
	toast("move #" .. Sel .. " saved → Moves tab (" .. #Hist .. ")")
end

ownGui.Parent = PG
showTab("Record")
for _, d in { 1, 3, 8 } do task.delay(d, function() if UI.refreshRecord then pcall(UI.refreshRecord) end end) end

sec("wiring", function()
	cn(UIS.InputBegan:Connect(g(function(inp, proc)
		if proc then return end
		local plain = not (pages.Combat.Visible or pages.Auto.Visible)
		if inp.KeyCode == Enum.KeyCode.F6 then
			if Rec.state == "recording" then stopRec("manual") else if plain then X.plainRec() end startRec("manual") end
		elseif inp.KeyCode == Enum.KeyCode.F7 then
			if Rec.state == "armed" then setState("idle") else if plain then X.plainRec() end arm() end
		elseif inp.KeyCode == Enum.KeyCode.F8 then
			toggleWin()
		elseif inp.KeyCode == Enum.KeyCode.F9 then
			hitPhase()
		end
	end)))
	cn(workspace.DescendantAdded:Connect(g(onDesc)))
	pcall(X.wireInputs)
	cn(workspace.ChildAdded:Connect(g(function(c) pcall(X.onTop, c) end)))
	cn(SND.DescendantAdded:Connect(g(function(d) if d:IsA("Sound") then hookSnd(d) end end)))
	cn(PG.DescendantAdded:Connect(g(function(d)
		if d:IsA("Sound") then hookSnd(d) return end
		onGui(d)
	end)))
	cn(LIGHT.ChildAdded:Connect(g(onScreen)))
	cn(workspace.Terrain.ChildAdded:Connect(g(function(c)
		if Rec.state == "idle" or not C.Terrain then return end
		if c:IsA("Attachment") or c:IsA("ParticleEmitter") or c:IsA("Trail") or c:IsA("Beam") or hasVis(c) then task.defer(g(process), c, now()) end
	end)))
	local function hookCam(c)
		if not c then return end
		cn(c.ChildAdded:Connect(g(onScreen)))
	end
	hookCam(workspace.CurrentCamera)
	cn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(g(function() hookCam(workspace.CurrentCamera) end)))
	local function tree(r)
		for _, d in pairs(r:GetDescendants()) do
			if d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" then hookRem(d) end
		end
		cn(r.DescendantAdded:Connect(g(function(d)
			if d:IsA("RemoteEvent") or d.ClassName == "UnreliableRemoteEvent" then hookRem(d) end
		end)))
	end
	task.spawn(g(function() pcall(tree, REP) end))
	cn(LP.CharacterAdded:Connect(g(function(c) task.defer(g(trackChar), c) end)))
	if LP.Character then task.defer(g(trackChar), LP.Character) end
	for _, p in pairs(P:GetPlayers()) do
		if p ~= LP then cn(p.CharacterAdded:Connect(g(function(c) task.defer(g(trackChar), c) end))) end
	end
	cn(P.PlayerAdded:Connect(g(function(p) cn(p.CharacterAdded:Connect(g(function(c) task.defer(g(trackChar), c) end))) end)))
	cn(RS.Heartbeat:Connect(g(hb)))
	pcall(function() RS:UnbindFromRenderStep("MLCam2") end)
	RS:BindToRenderStep("MLCam2", Enum.RenderPriority.Last.Value, g(camStep))
	task.spawn(g(function()
		local slow = 0
		local hidden = false
		while GENV.__MoveLogger == Self do
			task.wait(1 / math.clamp(C.FeedHz, 1, 30))
			slow = slow + 1
			local showing = win.Visible and not mini
			-- (3.16: hidden while recording, if asked - and back after)
			if C.HideWhileRec and Rec.state == "recording" and win.Visible then
				win.Visible, hidden = false, true
			elseif hidden and Rec.state ~= "recording" then
				win.Visible, hidden = true, false
			end
			if showing and pages.Record.Visible and UI.feedDraw then pcall(UI.feedDraw) end
			if C.PerfHud then
				local fps = 1 / math.max(1e-3, X.dt or 1 / 60)
				stat.Text = (Rec.state == "recording" and string.format("%s %.1fs", Rec.phase == "startup" and "startup" or "rec", now() - Rec.t0) or (X.finishing and "saving…" or Rec.state))
					.. string.format(" · %d fps · %.1fms", fps, X.workMs or 0) .. (X.jobsLeft() > 0 and (" · " .. X.jobsLeft() .. " queued") or "")
			elseif Rec.state == "recording" then
				stat.Text = string.format("%s %.1fs", Rec.phase == "startup" and "startup" or "rec", now() - Rec.t0)
			elseif X.finishing then
				stat.Text = "saving…"
			end
			-- (the rest ~4 times a second, as before - and only for the tab you're looking at)
			if slow * (1 / math.clamp(C.FeedHz, 1, 30)) >= 0.25 then
				slow = 0
				if Rec.state == "recording" and showing then
					if pages.Record.Visible then UI.refreshRecord() end
					if pages.Combat.Visible and UI.refreshCombat then pcall(UI.refreshCombat) end
				end
			end
		end
	end))
end)

print("[MoveLogger] v3.34 loaded")
end
__MLUI()

end
print("[MoveLogger] loading…")
local __ok, __err = xpcall(function()  local __pf = function(t, k, f) if t[k] == nil then pcall(function() t[k] = f end) end end __pf(math, "round", function(x) return x >= 0 and math.floor(x + 0.5) or math.ceil(x - 0.5) end) __pf(math, "clamp", function(x, a, b) return math.max(a, math.min(b, x)) end) __pf(table, "unpack", unpack) __pf(table, "pack", function(...) return { n = select("#", ...), ... } end) __pf(table, "clear", function(t) for k in pairs(t) do t[k] = nil end end) __pf(table, "find", function(t, v) for i = 1, #t do if t[i] == v then return i end end return nil end)  return __ML_MAIN() end, function(e)
	return tostring(e) .. "\n" .. ((debug and debug.traceback) and debug.traceback() or "")
end)
if __ok then
	print("[MoveLogger] ready (F8 shows / hides)")
else
	warn("[MoveLogger] failed to start: " .. tostring(__err))
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		if not lp then warn("[MoveLogger] needs to run on the client: there is no LocalPlayer here") return end
		local gui = Instance.new("ScreenGui")
		gui.Name = "MoveLoggerError"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 10001
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0.9, 0, 0, 180)
		box.Position = UDim2.new(0.05, 0, 0, 60)
		box.BackgroundColor3 = Color3.fromRGB(40, 12, 16)
		box.TextColor3 = Color3.fromRGB(255, 200, 200)
		box.TextSize = 13
		box.TextWrapped = true
		box.MultiLine = true
		box.ClearTextOnFocus = false
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.TextYAlignment = Enum.TextYAlignment.Top
		box.Text = "MoveLogger failed to start (screenshot / copy this):\n" .. tostring(__err)
		box.Parent = gui
		gui.Parent = lp:WaitForChild("PlayerGui")
	end)
end
