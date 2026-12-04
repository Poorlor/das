# Parkour prototype

`Place1.rbxl` is the untouched original. `ParkourPrototype.rbxl` is the local working copy; editing `src` alone does **not** update the place. Scripts are installed in Studio and saved into the working copy.

## Controls and practice map

- First person on PC and touch; mouse cursor hidden. R15 legs and matching foreground arms follow the same distance-paced running cycle, with smoothed action transitions instead of the default speed-scaled Roblox running track. A small neutral-colored foreground torso appears when looking down; the real torso is hidden locally to prevent camera clipping. Sliding holds a tucked, asymmetrical body pose rather than running legs.
- **Jump / Space / phone Jump**: normal jump on the ground, airborne wall kick at the two metal walls on the main route, or grab and automatically pull up at the dedicated wall in the practice yard.
- Forward input on PC or touch automatically builds from a 16-stud/s start to a 38-stud/s run (44 with Sprint), with slower strafing and limited air steering. No extra sprint key is required. Speed changes the field of view and pumps the first-person arms.
- **C / Паркур**: slide when running on the ground. After the server checks the request, the character glides at a constant speed for 0.85 seconds without needing to hold W; steering is limited, and the body lowers by changing humanoid hip height while the camera and limbs move with it. Jump during the middle of a slide to carry momentum into a longer jump. It does **not** reduce the character collider, so do not build a required low tunnel yet.
- The main course now reaches `z=330` and still has five ordered round checkpoints. The practice yard branches right from the start and contains a slide lane, jump blocks and a ledge wall. The yard stays open during voting/results and is not part of the timed course. Dark building silhouettes mark the longer route.
- Server rounds and voting remain: 8-second vote, 65-second round, 6-second results; modifiers are Sprint and High Jump. PC voting uses **1** and **2** without a mouse cursor; touch shows vote buttons.

## Studio checks and limits

MCP Play tests confirmed the generated course, cursor hidden, first-person view in a screenshot, the server's grab → pull sequence landing on the practice deck, wall kick, and ordered finish checkpoints. The iPhone 17 Pro Studio simulator showed the touch button and voting controls. Movement checks measured the ramp to 38 studs/s in ~1 second and the Sprint modifier's ramp to 44. On the latest slide, speed held at ~46 studs/s through the action and hip height returned to normal afterward; the slide jump carried ~55 studs/s horizontally. Repeat the full route and competitive timing on this version.

This is still a **prototype**, not a frame-for-frame copy of Dying2Parkour or Dying Light: the reference game's internal movement parameters are not public, there are no authored/motion-captured animation assets or physically prone collider, and no real-world phone or multiplayer feel test yet. The first-person torso uses a neutral color rather than the avatar's shirt texture; avatar cosmetics and body proportions need a separate visual pass. The grab works only on the named practice wall; the wall kick works on the named side walls. Movement security is insufficient for ranked prizes, and no shop, roll, or durable records exist.
