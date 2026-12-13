-- XP farm: holds throttle + wheelie while you're on your bike. Pizza/Presents jobs
-- don't give XP, but riding (especially wheelieing) does. Get on your own bike first,
-- then press Start in XP mode -- the script takes it from there. Stop with the panel.
local env = getgenv and getgenv() or _G
local run = {}
env.XpFarm = run
env.XpFarmStatus = "Get on your bike!"
local plr = game.Players.LocalPlayer

local THROTTLE = 0x57 -- W
local WHEELIE = 0xA2 -- Left Control (WheelieToggleAlt is Left Shift, 0xA0)
local BRAKE = 0x53 -- S

local function alive() return env.XpFarm == run end

local held = {}
local function hold(vk)
	if not held[vk] then
		held[vk] = true
		pcall(keypress, vk)
	end
end
local function release(vk)
	if held[vk] then
		held[vk] = false
		pcall(keyrelease, vk)
	end
end
local function releaseAll()
	for vk in pairs(held) do pcall(keyrelease, vk) end
	held = {}
end

local function mounted()
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return hum and hum.SeatPart ~= nil
end

local function rootSpeed()
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return root and root.AssemblyLinearVelocity.Magnitude or 0
end

task.spawn(function()
	local told = false
	local stuckSince = nil
	while alive() do
		if not mounted() then
			releaseAll()
			env.XpFarmStatus = "Get on your bike!"
			if not told then
				print("XP farm: get on your own bike, I'll take it from there")
				told = true
			end
			task.wait(1)
		else
			told = false
			hold(THROTTLE)
			hold(WHEELIE)

			if rootSpeed() < 2 then
				stuckSince = stuckSince or os.clock()
				if os.clock() - stuckSince > 2.5 then
					-- stuck on something: back off and try again
					env.XpFarmStatus = "Stuck, backing up..."
					release(THROTTLE)
					release(WHEELIE)
					hold(BRAKE)
					task.wait(0.6)
					release(BRAKE)
					stuckSince = nil
				else
					env.XpFarmStatus = "Farming XP"
				end
			else
				stuckSince = nil
				env.XpFarmStatus = "Farming XP"
			end
			task.wait(0.2)
		end
	end
	releaseAll()
	if env.XpFarmStatus then env.XpFarmStatus = nil end
end)
