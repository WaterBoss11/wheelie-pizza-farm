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
- `pizza_radius.txt` containing a number of studs — change how much world stays loaded (default 400; too low can unload the pickup spot)
