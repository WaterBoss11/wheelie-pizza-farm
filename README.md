# Wheelie Life pizza farm

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/loader.lua"))()
```

For auto start after a fresh join, put that line in your executor's autoexec folder.

Needs `loadstring` and `game:HttpGet`. Auto rejoin also needs `queue_on_teleport` or autoexec. Tested on Solara only.

Discord updates (optional): put your own webhook URL in `pizza_webhook.txt` in your executor workspace. Every 5 minutes it posts your username, money, session earnings and time. Nothing is sent without that file.
