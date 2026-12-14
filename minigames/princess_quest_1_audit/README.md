# Princess Quest 1 browser port audit

This is a static inventory with targeted runtime tests. It does not establish full behavioral or audiovisual parity with the running Unreal game.

## Coverage

The comparison starts with the cooked Act1 level, the 16 script classes instantiated there, and linked Princess Quest gameplay, UI, game mode, material, enum and curve assets. The 35 packages below include 22 with bytecode. The shared Security Breach game instance, base game mode, general minigame controller, platform integrations and other acts are outside the comparison.

* [Function index](functions.csv) lists all 210 exported functions in those packages, 3,662 top-level bytecode expressions and 1,542 call sites. Related JS locations are review pointers, often at class level. A listed function may have branches without a browser equivalent.
* [Actor index](actors.csv) lists 133 level instances across script classes, spotlights, ambient sounds and the post-process volume. Matching names establishes presence only. The browser level also has 708 sprite placements, 160 colliders and 74 pit tiles.
* All 14 standalone spotlights, 28 floor torch actors and 22 wall torch actors have browser records. The two low window lights use projected pane art. The player uses two lantern lobes and an ambient fill. Exposure, falloff, surface response, window spill and bloom are browser approximations.
* The level post-process volume references GlitchMat_PostProcess_Inst at weight 1. Its channel values and blueprint timelines are present in the port. The exact sampling, randomness and shader blend were not recovered. No frame capture or audio recording from a running original was compared.

## Findings and changes

The opening uses cubic pixel-grid and switch curves from seconds 1 through 4. A chest pickup or damage uses a 50–500 range with the switch held for a random 0.5–1 second. The old generic line effect was removed. The ending uses its own cubic and linear keys.

The two bridges now play the stone-door event. The stairs no longer do. A wrong grave sequence no longer plays a lock sound. Remaining at a locked door no longer retriggers it every second. Chest interaction and item pickup both remain because ChestBP and PlayerPawn issue separate events. The mix uses browser gain and limited ambient voices, so it will differ from Wwise.

The port now uses the separate five-second light curves and the wall torch atlas states. Lightning follows the graveyard spotlight instead of a permanent puzzle light. The floor flame runs at 5 fps, fence and bridge at 15 fps, wood doors at 15 fps, throne doors at 8 fps and the boss key icon at 12 fps. The shallow corridor steps have their own scale curve.

## Chrome checks

A seeded pathfinding run completed Act 1 with enemies and damage active. Other seeds died on the same route. This test demonstrates reachability, not a difficulty match. Separate checks exercised both stair exits, pit contact at a triangle sample per tile, bat release, walker attack damage, door re-entry, opening and damage curves, chest events, bridge and grave sounds, boss mute and resume, and one-shot tentacle frame progression. All 56 embedded audio clips loaded. All 708 placed sprites resolved to a static or animated asset. Audio checks used browser events and metadata, not a listening comparison.

## Package review

Line references point into [the reviewed HTML](../princess_quest_1.html).

| Package | Functions | Related browser code | Finding or remaining difference |
| --- | ---: | --- | --- |
| AA_MainMat | 0 | drawSprite L1290, renderLightmap L1440 | Canvas texture sampling and light multiplication approximate the sprite material. |
| Act1 | 20 | update L652, openDoorByName L586, sampleTrack L635, updateEnding L1175 | Chained puzzles, two bridges, the fence and weather. Save slots and Unreal lifecycle events are outside the browser game. |
| BossBP | 5 | updateEnding L1175, drawBoss L1187, drawGrabbingTentacles L1199 | Timed message, torch shutdown and one-shot tendrils. Browser completion replaces the arcade save and level change. |
| BridgeBP | 4 | update L652, render L1613 | Eight frames at 15 fps. Both bridges use stone-door audio. |
| CameraZoomCurve_ThroneRoom | 0 | render L1613 | Unused in the port. Source arm length changes from 1200 to 1600 over 1100 units. |
| CameraZoomTrigger_ThroneRoom | 5 | render L1613 | Fixed browser framing is intentional to prevent map edges from appearing. Camera boom interpolation is absent. |
| ChestBP | 4 | canOpenChest L620, update L652 | Chest sound and small item sound originate in separate blueprints. |
| ChestContents | 0 | update L652 | Heart container, small key and boss key used here. |
| DefaultLitSpriteMaterial4 | 0 | drawAnim L1319, renderLightmap L1440 | Shared enemy material. Canvas lacks the original lit material pass. |
| Directions | 0 | playerAnimation L1567 | Directional animation keys. |
| DoorBP | 13 | update L652, drawDoor L1338, atDoor L452 | Door attempts use entry edges. Open and close use separate art and timings. Overlap geometry and transitions are approximate. |
| DoorType | 0 | drawDoor L1338, update L652 | Wood, throne and stone variants. |
| EnemyChaseSpeed | 0 | chaseSpeed L1071 | Distance keys 0, 300 and 600. |
| EnemyChild_Basic | 6 | updateWalker L1078, updateEnemyAudio L252 | Windup, hit frame, search and randomized activation. One ambient voice per family. |
| EnemyChild_Bat | 8 | updateBat L1042, endBite L998 | Timed release, bite cooldown, contact and exit reset. |
| EnemyChild_Spider | 16 | — | No spider placed in Act 1. Shared reference only. |
| EnemyDirections | 0 | moveEnemy L1027, updateWalker L1078 | Walker facing and attack directions. |
| EnemyParent | 12 | updateEnemies L1111, moveEnemy L1027, updateEnemyAudio L252 | Range checks and attack states. Navigation, audio attenuation and perception approximate engine services. |
| EnemyType | 0 | updateEnemies L1111 | Bat and basic walker dispatch. |
| FenceBP | 5 | update L652, render L1613 | Fence overlap, 13-frame rise and five ambush activations. |
| GlitchMat_PostProcess | 0 | postProcess L1237 | The compiled material references the parameter collection. The browser reconstructs the effect without its shader graph. |
| GlitchMat_PostProcess_Inst | 0 | postProcess L1237 | RedShift 0.01 and GreenShift −0.05. Channel sampling is an approximation. |
| GlitchParameters | 0 | glitchSettings L1224 | Switch, MinPixelate and MaxPixelate drive opening, pickup, damage and ending effects. |
| GraveBP | 5 | update L652 | Ordered puzzle and reset. A failed sequence no longer plays a door sound. |
| HeartDropBP | 5 | — | Shared enemy drop path. No enemy kills in the unarmed Act 1 route. |
| PlayerPawn | 39 | update L652, drawPrincess L1585, damagePlayer L1152, glitchSettings L1224 | Movement, interaction, lamp, item and damage paths. Collision uses planar contacts instead of UE physics. |
| PlayerUI | 31 | renderHUD L1833, showBanner L579, drawBossMessage L1209 | Hearts, key, item messages and boss glyphs. UMG layout and widget animations are partial. |
| PrincessQuestGM | 2 | loadAssets L209, startGame L571 | Browser loading replaces the engine loading screen. |
| SpiderProjectile | 3 | — | No projectile source placed in Act 1. |
| StairsBP | 5 | updateStairs L1127 | Both directions tested. Endpoint movement and camera fade approximate Unreal interpolation. |
| StepsBP | 6 | stepScale L1578 | The key corridor ramp scales the character. Its bounds approximate box overlap. |
| StepsCurve | 0 | stepScale L1578 | Cubic ramp from 1.05 at −30 to 1 at +30. |
| TorchBP | 9 | update L652, renderLightmap L1440, render L1613 | 5 fps flame, 5 s light curve, cone and interaction. Platform vibration is omitted. |
| TreeBP | 2 | depthAnchor L1374 | The original toggles Z on overlap. The port uses a foot-depth threshold. |
| WallTorchBP | 5 | renderLightmap L1440, render L1613 | Separate 5 s flicker track, two cones and lit/unlit atlas frames. Start phases are approximated. |
