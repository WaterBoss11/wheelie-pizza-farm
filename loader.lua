-- downloads the farm into your executor's workspace, then starts it
local BASE = "https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/"
for _, f in ipairs({ "pizza_auto.lua", "pizza_farm.lua", "pizza_gui.lua" }) do
	writefile(f, game:HttpGet(BASE .. f))
end
writefile("pizza_off.txt", "0")
loadstring(readfile("pizza_auto.lua"))()
