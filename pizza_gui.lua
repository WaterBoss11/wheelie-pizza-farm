-- Start/stop panel for pizza_farm.lua
local UIS = game:GetService("UserInputService")
local env = getgenv and getgenv() or _G
local BASE = "https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/"
local ok, parent = pcall(function() return gethui and gethui() or game:GetService("CoreGui") end)
if not ok or not pcall(function() return parent:GetChildren() end) then
	parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
end
local old = parent:FindFirstChild("PizzaGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Parent = "PizzaGui", false, 1000, parent

local frame = Instance.new("Frame")
frame.Size, frame.Position = UDim2.fromOffset(200, 110), UDim2.new(0, 20, 0.4, 0)
frame.BackgroundColor3, frame.Active, frame.Parent = Color3.fromRGB(30, 30, 35), true, gui
Instance.new("UICorner", frame)

local function make(class, y, h, text)
	local o = Instance.new(class)
	o.Size, o.Position, o.Text = UDim2.new(1, -20, 0, h), UDim2.fromOffset(10, y), text
	o.Font, o.TextSize, o.TextColor3 = Enum.Font.GothamBold, 16, Color3.new(1, 1, 1)
	o.BackgroundTransparency, o.BorderSizePixel, o.Parent = 1, 0, frame
	return o
end
make("TextLabel", 6, 24, "Pizza Farm")
local button = make("TextButton", 36, 40, "")
button.BackgroundTransparency = 0
Instance.new("UICorner", button)
local earned = make("TextLabel", 82, 20, "")
earned.TextSize = 13

local function paint()
	local on = env.PizzaFarm ~= nil and env.PizzaFarm ~= false
	button.Text = on and "STOP" or "START"
	button.BackgroundColor3 = on and Color3.fromRGB(190, 50, 50) or Color3.fromRGB(40, 160, 80)
end
button.Activated:Connect(function()
	if env.PizzaFarm then
		env.PizzaFarm = nil
		if writefile then writefile("pizza_off.txt", "1") end -- stay off after rejoin
	else
		if writefile then writefile("pizza_off.txt", "0") end
		loadstring(game:HttpGet(BASE .. "pizza_farm.lua"))()
	end
	paint()
end)

-- drag the panel (mouse or finger)
local from, start, finger
frame.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		from, start, finger = i.Position, frame.Position, i
	end
end)
local c1 = UIS.InputChanged:Connect(function(i)
	if from and (i == finger or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - from
		frame.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
	end
end)
local c2 = UIS.InputEnded:Connect(function(i)
	if i == finger or i.UserInputType == Enum.UserInputType.MouseButton1 then from = nil end
end)
gui.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() end)

task.spawn(function()
	while gui.Parent do
		paint()
		earned.Text = "Session earned: $" .. tostring(game.Players.LocalPlayer:GetAttribute("UB_EarnedSession") or 0)
		task.wait(0.5)
	end
end)
