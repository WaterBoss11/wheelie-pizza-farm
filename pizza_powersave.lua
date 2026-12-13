-- Cuts RAM/CPU/GPU use while the farm runs unattended. Toggle live from the
-- panel switch, or by hand: writefile("pizza_powersave.txt", "0" or "1").
-- Change the FPS cap: writefile("pizza_fps.txt", "30") (default 15).
-- Change the streaming radius: writefile("pizza_radius.txt", "300") (default 400).
local env = getgenv and getgenv() or _G
if env.PizzaPowersave then return end
env.PizzaPowersave = true

local DEFAULT_FPS = 999 -- "off" value: effectively uncapped
local DEFAULT_RADIUS = 1024 -- Roblox's own usual default
local origTechnology = game.Lighting.Technology -- captured before we ever change it, to restore exactly
local mutedSounds = {} -- instance -> volume we overrode, so we can give it back

local function fget(path, default)
	local ok, v = pcall(function() return isfile and isfile(path) and readfile(path):gsub("%s+", "") end)
	return (ok and v and v ~= "" and v) or default
end

local function wantedOn()
	return fget("pizza_powersave.txt", "1") ~= "0" -- on by default
end

local function silence(s)
	if s:IsA("Sound") and mutedSounds[s] == nil then
		mutedSounds[s] = s.Volume
		s.Volume = 0
	end
end

local soundWatcher
local function apply(on)
	local fps = on and (tonumber(fget("pizza_fps.txt", "")) or 15) or DEFAULT_FPS
	pcall(function() if setfpscap then setfpscap(fps) end end)

	pcall(function()
		local ugs = UserSettings():GetService("UserGameSettings")
		ugs.SavedQualityLevel = on and Enum.SavedQualitySetting.QualityLevel1 or Enum.SavedQualitySetting.Automatic
	end)

	pcall(function()
		local Lighting = game:GetService("Lighting")
		Lighting.Technology = on and Enum.Technology.Compatibility or origTechnology
		Lighting.GlobalShadows = not on
		for _, fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("PostEffect") then fx.Enabled = not on end
		end
	end)

	pcall(function()
		local radius = on and (tonumber(fget("pizza_radius.txt", "")) or 400) or DEFAULT_RADIUS
		workspace.StreamingTargetRadius = radius
		if setsimulationradius then setsimulationradius(radius) end
	end)

	pcall(function()
		if on and not soundWatcher then
			for _, s in ipairs(game:GetDescendants()) do silence(s) end
			soundWatcher = game.DescendantAdded:Connect(silence)
		elseif not on and soundWatcher then
			soundWatcher:Disconnect()
			soundWatcher = nil
			for s, vol in pairs(mutedSounds) do
				if s.Parent then pcall(function() s.Volume = vol end) end
			end
			mutedSounds = {}
		end
	end)
end

local state = nil -- forces the first apply() even if wantedOn() is already the default
task.spawn(function()
	while true do
		local on = wantedOn()
		if on ~= state then
			state = on
			apply(on)
			print("Pizza farm: power-save " .. (on and "on" or "off"))
		end
		task.wait(1) -- so flipping the switch takes effect without a rejoin
	end
end)
