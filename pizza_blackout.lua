-- Covers the screen in solid black. Visual only: it hides the game, it does
-- not render less (see the README for what actually cuts GPU use).
-- Off by default. Turn on: writefile("pizza_blackout.txt", "1")
-- Turn off again: writefile("pizza_blackout.txt", "0") (no rejoin needed either way)
local env = getgenv and getgenv() or _G
if env.PizzaBlackout then return end
env.PizzaBlackout = true

local parent = gethui and gethui() or game:GetService("CoreGui")
local old = parent:FindFirstChild("PizzaBlackout")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PizzaBlackout"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 900 -- stays behind the farm panel (DisplayOrder 1000), so START/STOP is still reachable
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(1, 1)
frame.BackgroundColor3 = Color3.new(0, 0, 0)
frame.BorderSizePixel = 0
frame.Parent = gui

local function wanted()
	return isfile and isfile("pizza_blackout.txt") and readfile("pizza_blackout.txt"):gsub("%s+", "") == "1"
end

task.spawn(function()
	while gui.Parent do
		gui.Enabled = wanted()
		task.wait(1) -- so flipping the file on/off takes effect without a rejoin
	end
end)
