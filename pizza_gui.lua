-- Start/stop panel for pizza_farm.lua
local UIS = game:GetService("UserInputService")
local parent = gethui and gethui() or game:GetService("CoreGui")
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
	local on = getgenv().PizzaFarm ~= nil and getgenv().PizzaFarm ~= false
	button.Text = on and "STOP" or "START"
	button.BackgroundColor3 = on and Color3.fromRGB(190, 50, 50) or Color3.fromRGB(40, 160, 80)
end
button.Activated:Connect(function()
	if getgenv().PizzaFarm then
		getgenv().PizzaFarm = nil
		writefile("pizza_off.txt", "1") -- stay off after rejoin
	else
		writefile("pizza_off.txt", "0")
		loadstring(readfile("pizza_farm.lua"))()
	end
	paint()
end)

-- drag the panel
local from, start
frame.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then from, start = i.Position, frame.Position end
end)
local c1 = UIS.InputChanged:Connect(function(i)
	if from and i.UserInputType == Enum.UserInputType.MouseMovement then
		local d = i.Position - from
		frame.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
	end
end)
local c2 = UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then from = nil end
end)
gui.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() end)

task.spawn(function()
	while gui.Parent do
		paint()
		earned.Text = "Session earned: $" .. tostring(game.Players.LocalPlayer:GetAttribute("UB_EarnedSession") or 0)
		task.wait(0.5)
	end
end)

-- auto click "Yes" / "Nice" while the farm is on (uses your real mouse)
local pg = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local GuiService = game:GetService("GuiService")
local function shown(o)
	while o and o:IsA("GuiObject") do
		if not o.Visible then return false end
		o = o.Parent
	end
	return o ~= nil and o:IsA("ScreenGui") and o.Enabled
end
local function click(btn)
	local screen = btn:FindFirstAncestorOfClass("ScreenGui")
	local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
	if not screen.IgnoreGuiInset then p += GuiService:GetGuiInset() end
	mousemoveabs(p.X, p.Y)
	task.wait(0.05)
	mousemoverel(1, 1) -- lets Roblox register the hover
	task.wait(0.05)
	mouse1click()
end
local function find(path)
	local o = pg
	for name in path:gmatch("[^.]+") do
		o = o and o:FindFirstChild(name)
	end
	return o
end
task.spawn(function()
	while gui.Parent do
		if getgenv().PizzaFarm and (not isrbxactive or isrbxactive()) then
			local nice = find("KUiModal.UiModal.Card.Content.Buttons.Confirm")
			local label = nice and nice:FindFirstChild("Label", true)
			if label and label.Text == "Nice" and shown(nice) then click(nice) end
			local yes = find("KHud.Root.Delivery.Yes")
			if yes and shown(yes) then click(yes) end
		end
		task.wait(0.4)
	end
end)
