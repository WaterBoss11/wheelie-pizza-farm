-- Auto rejoin + resume for the pizza farm (Wheelie Life only).
-- Turn off: remove the loadstring from autoexec. Pressing STOP in the panel keeps the farm off after rejoins.
local GAME_ID = 10752097724
if game.GameId ~= 0 and game.GameId ~= GAME_ID then return end
local env = getgenv and getgenv() or _G
local BASE = "https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/"
if env.PizzaAuto then return end
env.PizzaAuto = true

if not game:IsLoaded() then game.Loaded:Wait() end
if game.GameId ~= GAME_ID then return end

local Teleport = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local plr = game:GetService("Players").LocalPlayer
local placeId = game.PlaceId

-- anti AFK: answer Roblox's idle warning so it doesn't kick after 20 minutes
plr.Idled:Connect(function()
	pcall(function()
		local user = game:GetService("VirtualUser")
		user:CaptureController()
		user:ClickButton2(Vector2.new())
	end)
end)

-- server change / teleport: run this again on the other side
local queue = queue_on_teleport or queueonteleport
	or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
if queue then
	queue('loadstring(game:HttpGet("' .. BASE .. 'pizza_auto.lua"))()')
else
	warn("Pizza farm: this executor can't queue on teleport, put the loadstring in autoexec")
end

-- disconnected or kicked: keep trying to join again
local rejoining = false
local function rejoin()
	if rejoining or GuiService:GetErrorMessage() == "" then return end
	rejoining = true
	task.spawn(function()
		while true do
			task.wait(10)
			pcall(Teleport.Teleport, Teleport, placeId, plr)
		end
	end)
end
GuiService.ErrorMessageChanged:Connect(rejoin)
rejoin()

pcall(function() loadstring(game:HttpGet(BASE .. "pizza_powersave.lua"))() end)
pcall(function() loadstring(game:HttpGet(BASE .. "pizza_blackout.lua"))() end)
pcall(function() loadstring(game:HttpGet(BASE .. "pizza_nopause.lua"))() end)
pcall(function() loadstring(game:HttpGet(BASE .. "pizza_fly.lua"))() end)

-- panel first, then the farm as soon as the character and job remote exist
loadstring(game:HttpGet(BASE .. "pizza_gui.lua"))()
if not plr.Character then plr.CharacterAdded:Wait() end
plr.Character:WaitForChild("HumanoidRootPart")
game:GetService("ReplicatedStorage"):WaitForChild("PackageJob")
task.spawn(function() loadstring(game:HttpGet(BASE .. "pizza_stats.lua"))() end)
local off = isfile and readfile and isfile("pizza_off.txt") and readfile("pizza_off.txt") == "1"
local mode = (isfile and readfile and isfile("pizza_mode.txt") and readfile("pizza_mode.txt"):gsub("%s+", "")) or "pizza"
local FARM_SCRIPTS = { pizza = "pizza_farm.lua", presents = "pizza_presents.lua", xp = "pizza_xp.lua" }
if not off and not env.PizzaFarm and not env.PresentsFarm and not env.XpFarm then
	loadstring(game:HttpGet(BASE .. (FARM_SCRIPTS[mode] or FARM_SCRIPTS.pizza)))()
end
