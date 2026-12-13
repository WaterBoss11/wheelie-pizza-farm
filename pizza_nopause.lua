-- Roblox pauses gameplay (physics/input) when the window loses focus or is minimized,
-- which would stop every farm mode cold. This keeps GameplayPaused off so AFK/minimized/
-- blacked-out play keeps actually running.
local env = getgenv and getgenv() or _G
if env.PizzaNoPause then return end
env.PizzaNoPause = true

local plr = game.Players.LocalPlayer

local function unpause()
	pcall(function()
		if plr.GameplayPaused then plr.GameplayPaused = false end
	end)
end

unpause()
plr:GetPropertyChangedSignal("GameplayPaused"):Connect(unpause)
