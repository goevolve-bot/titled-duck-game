# Titled Duck Game

A flock of ducks has arrived in Buttercup Brook. Rescue three ducklings from the butcher, make a mess of the high street and earn a thoroughly undeserved royal title.

![Two ducks at the wheel of their mint convertible](assets/getaway.jpg)

*Preview rendered from the original in-game models in Blender. Roblox supplies its own lighting and interface.*

## Play in Roblox Studio

1. Download [TitledDuckGame.rbxlx](TitledDuckGame.rbxlx) using the **Download raw file** button on GitHub. You can also download the repository ZIP and extract it.
2. Open the local place in Roblox Studio. The map is built at runtime, so the editor starts empty.
3. Press **Play** to spawn as a duck. For the getaway, start a **Server & Clients** test with two players. Both clients need to be in the same server.

Select a checklist row to point the yellow arrow at a destination. Click the title to show or hide the list. The hint panel cycles through unfinished tasks. Everyone on the server shares the checklist, titles and finale. One duck can finish all seven solo objectives. A second player adds an eighth objective, the getaway.

## Controls

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Waddle or swim | WASD | Left stick |
| Hop | Space | A |
| Grab, drop, deliver, peck, board or exit | E | X |
| Quack | Q | B |
| Dash | F | RB |
| Poo | P | Y |
| Next objective | R | LB |
| Show or hide checklist | T | Select the title on screen |
| Steering duck | Hold A or D | Hold B or RB |
| Pedal duck | Hold W or S | Hold B or RB |

Touch players use Roblox movement and the on-screen action buttons. In the car, hold the two buttons for your seat. Release to centre the wheel or coast.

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
- **Pink fountain** — Bring a berry or a beet to the basin. The beet can only be used once.
- **Pinwheels** — Dash past both windmills on the near bank.
- **Coronation** — Quack on the gold platform near the barn once the other objectives are complete. The flock wears crowns for 24 seconds before the village resets.

The butcher patrols the market bank and confiscates stolen goods on contact. Escape through the shallow brook or distract him. Unclaimed drops return to the stall after 18 seconds. Round progress lasts for this server session.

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

The last command uses Lua 5.3+ or `texlua`. It exercises the production round, guidance and driving modules with a small vector stand-in. The build check round-trips the XML and compares every embedded script with its source. Keep source and place changes together.

### Studio playtest checklist

- Run a solo round. Check the camera at the barn, a swim across the brook, both ingredient choices and a coronation.
- Use two clients to try both barn solutions, steal the cottage keys, swap seats, miss a gate and drive through all three.
- Reset a character while holding loot, then disconnect one client mid-drive. Check the item returns, the car stops and the remaining player can finish alone.
- Try a phone-sized viewport and a gamepad. Check that held steering and pedal buttons release when the input ends.
