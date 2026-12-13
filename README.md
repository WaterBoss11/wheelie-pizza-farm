# Wheelie Life pizza farm

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/loader.lua"))()
```

For auto start after a fresh join, put that line in your executor's autoexec folder.

Needs `loadstring` and `game:HttpGet`. Auto rejoin also needs `queue_on_teleport` or autoexec. Tested on Solara only.

## Panel

Drag the panel anywhere (mouse or touch). It has:
- A **Pizza / Presents / XP** switch — pick which farm runs:
  - **Pizza**: delivers pizza jobs non-stop. Pays the most, ~$7,900/min. Doesn't give XP (pizza jobs never do, in this game).
  - **Presents**: teleports to winter-event presents. Only works while a staff member has a `presents`/`presenthunt` event actively running on the server — it's a timed admin event, not a permanent feature, so the models can still be sitting on the map after it ends and simply won't give anything. When it is active it's slow anyway (~$1,100/min, capped by the server's own pickup-check speed).
  - **XP**: get on your own bike first, then start this mode. It holds throttle + the wheelie toggle for you (riding and wheelieing is what actually gives XP — jobs don't). Measured about 340 XP/min. It won't try to summon or buy you a bike; you have to already be seated.
- A big **START/STOP** button. Stopping writes `pizza_off.txt` so it also stays off after a rejoin, until you press Start again.
- **Power-save**, **Blackout** and **Fly** switches (see below) — flip live, no rejoin needed.

Roblox also pauses gameplay physics/input whenever the window loses focus or is minimized (`Player.GameplayPaused`), which would silently stop every mode above. `pizza_nopause.lua` forces that back off automatically so farming keeps running minimized, blacked out, or alt-tabbed away.

Everything the panel does can also be set by hand with `writefile`/`readfile` in your executor workspace, using the files named below — handy for setting things up before you even join.

Discord updates (optional): put your own webhook URL in `pizza_webhook.txt` in your executor workspace. Every 5 minutes it posts your username, money, session earnings and time. Nothing is sent without that file.

Power-save (on by default): caps the frame rate, drops graphics quality to the lowest, turns off shadows, and streams in less of the world around you, so Roblox uses far less RAM/CPU/GPU while you're away. Toggling it (panel switch, or by hand) takes effect immediately, no rejoin needed. Options, as files in your executor workspace:
- `pizza_powersave.txt` containing `0` — turn it off
- `pizza_fps.txt` containing a number — change the FPS cap (default 15)
- `pizza_radius.txt` containing a number of studs — change how much world stays loaded (default 400; too low can unload the pickup spot). Tested at 150 with the farm still earning normally.

Fully black screen (optional, off by default so friends watching aren't affected): the panel's Blackout switch, or `writefile("pizza_blackout.txt", "1")` in your executor workspace, covers the game in solid black. The farm panel stays visible on top. Switch it off to see the game again — no rejoin needed either way. This only hides what you see; it doesn't lower GPU/CPU use further. For that, minimizing the Roblox window (or switching focus away from it) does far more, since Windows throttles a minimized game's rendering almost to nothing — that's the real "render nothing."

Fly (off by default, purely for show — doesn't farm anything): needs you already seated on your own bike. The panel's Fly switch, or `writefile("pizza_fly.txt", "1")`, lifts the bike off the ground with you still on it, climbs straight up first (so nothing clips you mid-climb), then cruises forward holding a nose-up wheelie lean. Steer with A/D, nudge altitude with W/S. Turning it off (switch, or `"0"`) lands the bike safely wherever it's flying over instead of dropping it. Starting a farm mode or switching mode turns Fly off, and turning Fly on stops whatever farm was running — they don't run together. Note: a free, unpurchased dealership demo bike has its own short test-ride timer that ends the ride on its own after a few seconds, unrelated to this script -- if Fly seems to cut out fast, check you're not on one of those; it should hold up fine on a bike you actually own.
