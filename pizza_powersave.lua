-- Cuts RAM/CPU/GPU use while the farm runs unattended.
-- Turn off: writefile("pizza_powersave.txt", "0") in the executor workspace.
-- Change the FPS cap: writefile("pizza_fps.txt", "30") (default 15).
local env = getgenv and getgenv() or _G
if env.PizzaPowersave then return end
env.PizzaPowersave = true
if isfile and isfile("pizza_powersave.txt") and readfile("pizza_powersave.txt") == "0" then return end

local fps = tonumber(isfile and isfile("pizza_fps.txt") and readfile("pizza_fps.txt") or "") or 15
pcall(function() if setfpscap then setfpscap(fps) end end) -- biggest GPU/CPU saving: render far fewer frames

pcall(function() -- lowest texture/shadow/particle detail
	local ugs = UserSettings():GetService("UserGameSettings")
	ugs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end)

pcall(function() -- cheapest lighting engine, and drop the GPU-heavy post effects
	local Lighting = game:GetService("Lighting")
	Lighting.Technology = Enum.Technology.Compatibility
	Lighting.GlobalShadows = false
	for _, fx in ipairs(Lighting:GetChildren()) do
		if fx:IsA("PostEffect") then fx.Enabled = false end
	end
end)

pcall(function() -- a little CPU, mutes while you're away (and any sound added later)
	local function silence(s) if s:IsA("Sound") then s.Volume = 0 end end
	for _, s in ipairs(game:GetDescendants()) do silence(s) end
	game.DescendantAdded:Connect(silence)
end)

pcall(function() -- stream in less of the world around you (watch this if the pickup spot vanishes)
	local radius = tonumber(isfile and isfile("pizza_radius.txt") and readfile("pizza_radius.txt") or "") or 400
	workspace.StreamingTargetRadius = radius
	if setsimulationradius then setsimulationradius(radius) end
end)

print("Pizza farm: power-save on (fps cap " .. fps .. ")")
