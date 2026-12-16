# PROSTHESIS

The live campaign starts at `res://main_game.tscn`. `scenes/game/campaign.gd` defines room order, chapter entry points, and where a chapter practice session ends.

| Chapter | Rooms | Route |
| --- | --- | --- |
| Prototype Workshop | Office, fitting shop, Calibration, Load Frame, Field Test | Fit the prosthesis, learn jump heights and when to dash, then read the drones' charge and recovery. |
| Power Shaft | Breaker floor, Lift Well, Counterweight, Bus Bars | Ride to the live terraces and choose a low or high landing after the final swing. |
| Outer Works | Windbreak, West Truss, Skybridge, Gale Deck | Launch single swings, transfer between rings, and dash after the last release. The Skybridge carrier returns to the island. |
| Production Block | Sorting Floor, Switchyard, Press Line, Rolling Mill | Power the lower carrier with the isolator or dash from the inspection shelves. Read the press cycle before crossing. |
| The Last Relay | Signal Vault, Watch Room, Return Loop, Crown Channel, Uplink, Vestibule, Archive, Study | Rest at the watch room, climb the marked grip rails, and use the high rings to reach the transmitter. Enter the house, defeat four guards and counter the Director during recovery. |

## Controls

- A and D move. Shift runs. Space jumps. Release Space early for a shorter jump after fitting the prototype.
- W and S climb the brass grip rails in campaign rooms. Space pushes away from a grip rail. S drops through one-way shelves.
- X dashes once in the held direction. With no direction held, it dashes toward the facing direction. Solid ground and the square charge lamps restore the dash.
- Hold Ctrl when a ring is outlined to attach the tether. Steer during the swing, then release Ctrl to carry speed. Space also releases the tether. A dash cuts the tether and gives a new impulse.
- In the house, F fires a forward pulse. Dash through the shield or wait for an opening. Jump or grapple over the floor surge. Continue after a completed legacy Uplink save now enters the house.
- Left mouse strikes, E operates workbenches, switches and doors, and Esc pauses. Settings remap the movement and interaction keys.

## Saves and testing

The campaign uses the existing `story_progress_v1.json` slot. Continue starts at the last saved room or its return lamp and restores the fitted prosthesis and collected cells in the first two chapters. Chapter practice uses a separate in-memory state. Restart level resets the current room to its entrance.

`tests/motion_metrics.gd` measures stopping distance, jump distance and height, dash exit, lift momentum and a grazing corner. Set `PROSTHESIS_METRIC_SHOTS` to a directory to capture movement poses in a graphical run. `tests/movement_lab.gd` covers tether release timing, aimed attachment from a wall, and dashing before and after using the tether.

`tests/trials_regression.gd` drives all 25 rooms with keyboard and mouse events. `PROSTHESIS_TIMING_VARIATION` accepts `-1` or `1` to test nearby launch positions and input timings. `PROSTHESIS_SHOT_DIR` captures the route during a graphical run. `PROSTHESIS_SMALL_VIEW=1` selects 800×600 and `PROSTHESIS_FULLSCREEN=1` selects fullscreen. With `PROSTHESIS_CAPTURE_CHAIN=1`, the capture includes a frame sequence of the Crown Channel crossing.

`tests/route_audit.gd` tries nine patterns of periodic jumping and forward input in the campaign route rooms. It checks how quickly each return lamp restores the character. `PROSTHESIS_ENFORCE_ROUTES=1` also fails the check when one of these patterns reaches an open exit outside the Watch Room.
