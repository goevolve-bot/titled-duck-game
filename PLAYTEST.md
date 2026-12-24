# Playtesting from a PC or phone

Open the current [place](TitledDuckGame.rbxlx) locally in Roblox Studio. The village appears when you press **Play**. No Roblox publication is needed. You can run the [Studio checks](#studio-checks) manually or ask a connected local Codex session to do them.

## Connect the PC first

1. Open the repository folder in the Codex view of the desktop app on the same computer as Studio. Choose the local project.
2. In Studio, open **Assistant → … → Manage MCP Servers** and turn on **Enable Studio as MCP server**. Connect only clients you trust. The connection allows changes to open places.
3. Use **Quick connect → Codex CLI** if available. Alternatively, add a local stdio MCP server named `Roblox_Studio` in the host's Codex MCP settings. On Windows use `cmd.exe` with the two arguments `/c` and `%LOCALAPPDATA%\Roblox\mcp.bat`. On macOS use `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` without arguments. Restart the client after changing settings.
4. In the local project chat, ask “Use list_roblox_studios and report the name and ID of the Titled Duck Game place. Do not change anything.” Check for a green connection indicator in Studio. If it fails here, verify the launcher path, restart both apps and repeat the local check before pairing your phone.

[Roblox Studio MCP setup and tool reference](https://create.roblox.com/docs/studio/mcp)

## Continue from a phone

1. Update the desktop and mobile apps. Use the same account and workspace on both. On the PC go to **Settings → Connections → Control this Mac or PC → Set up** (or **Add**).
2. Scan the QR code with the phone and finish verification in ChatGPT. Open **Codex** or **Remote**, select the PC, and resume the local project chat. Leave the computer awake, online and running both apps.
3. Repeat the Studio listing request in that chat. If the local test worked but the host is missing, restart the desktop app and pair again. Check workspace permissions for remote control. Opening an ordinary cloud conversation on the phone will not attach the PC's local Studio tools.

The remote connection has its own relay. There is no need to expose Studio on a network port. See [OpenAI remote connections](https://learn.chatgpt.com/docs/remote-connections).

## Studio checks

A starting request for the connected project chat:

> List connected Studio instances and select the local TitledDuckGame place. Read PLAYTEST.md. Start a fresh Play test. Run tests/studio_collisions.lua in the server context, capture the client view at spawn and in the market, try the solo checks below and inspect the console for errors. Report what you observed and which checks still need a second client or a controller. Stop the test afterwards. Do not edit or publish the place.

### Collision probe

In a fresh Play session, select the **Server** context and run the contents of [studio_collisions.lua](tests/studio_collisions.lua) in the Command Bar or via server-side `execute_luau`. Expect eight PASS lines. The script uses the duck collision group, checks the height of five surfaces and sweeps a torso-sized box through the trolley lane, shop entrance and cottage doorway. It makes no changes. After both players open the house, run it again with `expectOpen = true` in the test snippet. The door must now allow passage.

### Solo checks

- Walk from spawn to both bridges, wade into the river and get out on each bank. Check that the camera keeps the duck visible and the arrow points to the selected job.
- Try the pan before the shopper arrives. Stand still through the order, then hop again. Only the last landing should score. Check that the dial swings and the shopper reacts.
- Try putting CLOSED on the occupied post, then hide the hours and complete the swap. Tip the jam, step in it, stand still, walk, rinse in the river and finish the trail. Check each score changes once.
- Leave the duck near the barn for 24 seconds. Capture the cloud, move away and check it disappears. Try three empty-bill Use attempts in an empty area after the cooldown. Check again after a character reset.
- Check the checklist, hint and touch controls in a phone-sized viewport. Use the Studio Controller Emulator to inspect Xbox prompts. Confirm physical stick and trigger feel with a real controller.

### Two-client checks

Use **Server & Clients** with two players. Test a different hint on each client. Ride and push through one stand, release the handle, swap places and finish the course. Disconnect the rider in another round. Check that nobody stays frozen and solo coronation is still available. Try both getaway seats, swap, test braking and verify that lifting off the controls returns to neutral.

See the [full village checklist](README.md#studio-playtest-checklist) for the remaining interactions.
