-- Auto rejoin + resume for the pizza farm (Wheelie Life only).
-- Turn off: delete autoexec/pizza_auto.lua. Pressing STOP in the panel keeps the farm off after rejoins.
local GAME_ID = 10752097724
if game.GameId ~= 0 and game.GameId ~= GAME_ID then return end
local env = getgenv()
if env.PizzaAuto then return end
env.PizzaAuto = true

if not game:IsLoaded() then game.Loaded:Wait() end
if game.GameId ~= GAME_ID then return end

local Teleport = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local plr = game:GetService("Players").LocalPlayer
local placeId = game.PlaceId

-- server change / teleport: run this again on the other side
queue_on_teleport([[loadstring(readfile("pizza_auto.lua"))()]])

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

-- resume the farm once the character and job remote are there
if not plr.Character then plr.CharacterAdded:Wait() end
game:GetService("ReplicatedStorage"):WaitForChild("PackageJob")
task.wait(8) -- let your data load
loadstring(readfile("pizza_gui.lua"))()
if not (isfile("pizza_off.txt") and readfile("pizza_off.txt") == "1") and not env.PizzaFarm then
	loadstring(readfile("pizza_farm.lua"))()
end
