# Titled Duck Game

A flock of ducks has arrived in Buttercup Brook. Rescue three ducklings from the butcher, make a mess of the high street and earn a thoroughly undeserved royal title.

![Two ducks at the wheel of their mint convertible](assets/getaway.jpg)

*Preview rendered from the original in-game models in Blender. Roblox supplies its own lighting and interface.*

## Play in Roblox Studio

1. Download [TitledDuckGame.rbxlx](TitledDuckGame.rbxlx) using the **Download raw file** button on GitHub. You can also download the repository ZIP and extract it.
2. Open the local place in Roblox Studio. The map is built at runtime, so the editor starts empty.
3. Press **Play** to spawn as a duck. For the getaway and trolley, start a **Server & Clients** test with two players. Both clients need to be in the same server.

Select a checklist row to point the yellow arrow at a destination. Click the title to show or hide the list. Click the hint panel to cycle through unfinished tasks. Everyone on the server shares the checklist, titles and finale. There are 14 solo objectives including the coronation. A second player adds the runaway trolley and getaway for a total of 16. If a partner leaves, finished co-op pranks keep their credit and unfinished ones become optional.

See [Playtesting from a PC or phone](PLAYTEST.md) to connect Studio to a local Codex session, check collisions and test the controls.

## Controls

| Action | Keyboard | Xbox controller |
| --- | --- | --- |
| Waddle or swim | WASD | Left stick |
| Hop | Space | A |
| Use, steal, throw, stash, roll, board or exit | E | X |
| Quack | Q | B |
| Dash | F | RB |
| Poo | P | Y |
| Next objective | R | D-pad right or LB |
| Previous objective | Click a row | D-pad left |
| Show or hide checklist | T | D-pad up |
| Change checklist page | Click Page | D-pad down |
| Steering duck | Hold A or D | Left stick left or right |
| Pedal duck | Hold W or S | RT for gas, LT for brake and reverse |

Touch players use Roblox movement and the on-screen action buttons. In the car, hold the two buttons for your seat. Release to centre the wheel or coast.

## Thought clouds

A private cloud above your duck suggests one next step. A duck carrying the green sign might wonder where to hide it. A duck beside the scales gets a cue about when to jump. Each player sees their own hints, even when the flock is working on different pranks.

The game looks for 24 seconds within a 12-stud radius, 65 seconds of travelling without progress, or three attempts at the same action in seven seconds without progress. It gives the server 1.5 seconds to confirm repeated actions. Progress or moving more than six studs clears a cloud. It fades after eight seconds and waits at least 42 seconds between hints. These checks run on the player's device.

## Pear Store and Buttercup Market

- **Dunk the Pear One** — Find the mint storefront with the pear logo between the greengrocer and the barn. Step inside and use the phone on the centre display. Escape to either riverbank or either footbridge. The action changes to **Throw**. Press X or E to toss the phone. The whole flock earns credit when it hits the water. On dry land you can drop it for a teammate.
- **Make the milk bottle smash** — Follow Daisy between the dairy and the bakery. Wait for her to pick up a glass bottle and show **Quack now!**. Get close and press B or Q. If you miss, she makes another delivery every 12 seconds.
- **Steal fruit and veg** — Carry one apple or berry and one carrot, beet or cabbage to the picnic basket by the west bridge. Pip chases the duck with the produce. A partner without produce can quack nearby to draw him away. Playing solo? Dash across the water before he catches up. Stashing an item replenishes its market display.
- **Bowl over the tins** — Push the big pumpkin by the orchard stall with X or E, or dash into it. Watch it roll down the promenade and knock over six tins.
- **Rig the scales** — Look for the shopper in pink by the west bridge. Jump onto the brass pan while she buys carrots. If you're already on the scales, hop again.
- **Runaway trolley** — With two ducks and empty bills, use **Ride** by the basket outside the Pear Store. A partner uses **Push** at the red handle on the left, then walks or dashes right through three fruit stands. Use **Exit** or **Let go** to swap. Smashed displays stay down.
- **Fake a market closing** — Take the green hours from the riverside post, hide them in the empty crate to the right, then hang the red CLOSED sign from the hay bales on the same post. A friend can collect the replacement while you hide the original.
- **Jam disaster** — Tip the bakery jar, step into the raspberry puddle and leave ten webbed footprints between you. The river rinses your feet and jam wears off after 18 seconds. Walk through the puddle again to get sticky.

## The getaway

1. Select **Co-op getaway**. Meet on the road side of Rosehip Cottage, the pink cutaway house across the lawn from the pond.
2. Put a different duck on each brass pressure plate at the same time. The door opens for the whole flock.
3. Walk inside and use the table to steal the car keys. They unlock the mint convertible parked outside.
4. Board with empty bills. The first duck steers. The second duck controls the accelerator and brake. Both seats must be occupied for the car to move.
5. Thread the three striped gates in order. Brake before a turn and hold the brake to reverse. Miss a gate and the car returns to the last checkpoint. Exit to swap roles. An empty seat stops the car, and a new partner can take over.

## Village secrets

- **Barn rescue** — Take the brass key by the bakery to the barn, or peck the latch three times while the butcher is away or distracted. A nearby quack buys a few seconds. The freed ducklings run to the lily pond.
- **Sidewalks** — Leave a little surprise on each blue patch by the bakery, postbox and fountain. The butcher pauses for four seconds if he steps in one.
- **Village cats** — Quack near all three sleeping cats.
- **Special delivery** — Post a carrot or a beet in the red postbox.
- **Pink fountain** — Bring a berry or a beet to the basin. The beet can go in the fountain or the postbox once per round.
- **Pinwheels** — Dash past both windmills on the near bank.
- **Coronation** — Quack on the gold platform near the barn once the other objectives are complete. The flock wears crowns for 24 seconds before the village resets.

The butcher patrols the market bank and confiscates the brass key or the Pear One on contact. Pip handles stolen produce. Escape through the shallow brook or distract him. Unclaimed drops return to the stall after 18 seconds. Round progress lasts for this server session.

## Audio

The quack works as a visible call and a gameplay action out of the box. To make it audible, import [assets/quack.wav](assets/quack.wav) as a Roblox audio asset under the experience owner and grant the experience permission to use it. Set `quackSound` to `"rbxassetid://YOUR_NUMERIC_ID"` in **ReplicatedStorage → DuckShared → Village**. For source builds, edit [Village.lua](src/shared/Village.lua) and rebuild. No uploaded sound ID is bundled.

## Development

The models use original geometry created from Roblox parts. No toolbox packages, external meshes or third-party scripts are required.

- [src/shared](src/shared) holds objectives, interaction distances, getaway coordinates and shape constructors.
- [src/server](src/server) builds the village and character rig, validates actions, controls the butcher and simulates driving.
- [src/client](src/client) renders the ducks and car, animates the rescue, and handles the camera, input and HUD.

The [Rojo project](default.project.json) maps the source folders onto Roblox services. For a dependency-free place build use Python 3.9+ from the project root.

```sh
python3 tools/build.py
python3 tools/build.py --check
lua tests/round.lua
```

The last command uses Lua 5.3+ or `texlua`. It exercises the production round, market pranks, private hints, guidance, seller, driving and controller modules with a small vector stand-in. The build check round-trips the XML and compares every embedded script with its source. Keep source and place changes together.

### Studio playtest checklist

Start with the [collision probe and new market checks](PLAYTEST.md#studio-checks).

- Run a solo round. Check the camera at the barn, a swim across the brook, both ingredient choices and a coronation.
- Use two clients to try both barn solutions, steal the cottage keys, swap seats, miss a gate and drive through all three.
- Reset a character while holding loot, then disconnect one client mid-drive. Check the item returns, the car stops and the remaining player can finish alone.
- Try the milk scare before and during a delivery. Have a friend distract Pip, deliver both picnic categories and knock over the tins. Check that a dropped Pear One can change hands and that the score only updates at splashdown.
- With an Xbox controller, cycle the checklist with the D-pad, press X to steal and throw, B to quack, RB to dash and Y to poo. Check that the steering duck can use the left stick while the other duck uses RT and LT. Test a phone-sized viewport and release each held control.
