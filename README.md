# Wheelie Life pizza farm

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/loader.lua"))()
```

For auto start after a fresh join, put that line in your executor's autoexec folder.

Needs `loadstring` and `game:HttpGet`. Auto rejoin also needs `queue_on_teleport` or autoexec. Tested on Solara only.

Discord updates (optional): put your own webhook URL in `pizza_webhook.txt` in your executor workspace. Every 5 minutes it posts your username, money, session earnings and time. Nothing is sent without that file.

Power-save (on by default): caps the frame rate, drops graphics quality to the lowest, turns off shadows, and streams in less of the world around you, so Roblox uses far less RAM/CPU/GPU while you're away. Options, as files in your executor workspace:
- `pizza_powersave.txt` containing `0` — turn it off
- `pizza_fps.txt` containing a number — change the FPS cap (default 15)
- `pizza_radius.txt` containing a number of studs — change how much world stays loaded (default 400; too low can unload the pickup spot). Tested at 150 with the farm still earning normally.

Fully black screen (optional, off by default so friends watching aren't affected): `writefile("pizza_blackout.txt", "1")` in your executor workspace covers the game in solid black. The farm panel stays visible on top. Set it back to `0` to see the game again — no rejoin needed either way. This only hides what you see; it doesn't lower GPU/CPU use further. For that, minimizing the Roblox window (or switching focus away from it) does far more, since Windows throttles a minimized game's rendering almost to nothing — that's the real "render nothing."
