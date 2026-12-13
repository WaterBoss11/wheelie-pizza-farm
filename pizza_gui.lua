-- Control panel for the pizza/presents farm, power-save and blackout.
local env = getgenv and getgenv() or _G
local BASE = "https://raw.githubusercontent.com/WaterBoss11/wheelie-pizza-farm/main/"
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local ok, parent = pcall(function() return gethui and gethui() or game:GetService("CoreGui") end)
if not ok or not pcall(function() return parent:GetChildren() end) then
	parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
end
local old = parent:FindFirstChild("PizzaGui")
if old then old:Destroy() end

-- small file helpers, safe on executors missing some of these
local function fget(path, default)
	local ok2, v = pcall(function() return isfile and isfile(path) and readfile(path):gsub("%s+", "") end)
	return (ok2 and v and v ~= "" and v) or default
end
local function fset(path, value)
	pcall(function() if writefile then writefile(path, value) end end)
end

local mode = fget("pizza_mode.txt", "pizza") -- "pizza" or "presents"

local PALETTE = {
	bg = Color3.fromRGB(24, 25, 31),
	panel = Color3.fromRGB(32, 34, 42),
	accent = Color3.fromRGB(255, 140, 66), -- pizza orange
	accent2 = Color3.fromRGB(86, 180, 255), -- presents blue
	accent3 = Color3.fromRGB(196, 140, 255), -- xp purple
	good = Color3.fromRGB(67, 181, 129),
	bad = Color3.fromRGB(237, 66, 69),
	dim = Color3.fromRGB(58, 60, 70),
	text = Color3.fromRGB(235, 236, 240),
	sub = Color3.fromRGB(160, 163, 175),
}

local MODES = {
	{ id = "pizza", label = "🍕 Pizza", title = "🍕 Pizza Farm", color = PALETTE.accent, script = "pizza_farm.lua", env = "PizzaFarm" },
	{ id = "presents", label = "🎁 Presents", title = "🎁 Presents Farm", color = PALETTE.accent2, script = "pizza_presents.lua", env = "PresentsFarm" },
	{ id = "xp", label = "✨ XP", title = "✨ XP Farm", color = PALETTE.accent3, script = "pizza_xp.lua", env = "XpFarm" },
}

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "PizzaGui", false, 1000, false
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(270, 332)
frame.Position = UDim2.new(0, 20, 0.35, 0)
frame.BackgroundColor3 = PALETTE.bg
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(50, 52, 62)
stroke.Thickness = 1

local layout = Instance.new("UIListLayout", frame)
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local pad = Instance.new("UIPadding", frame)
pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)

-- drag handle / title bar (mouse and touch)
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 26)
header.BackgroundTransparency = 1
header.LayoutOrder = 0
header.Parent = frame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "🍕 Pizza Farm"
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextColor3 = PALETTE.text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function drag(handle)
	local from, start, finger
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			from, start, finger = i.Position, frame.Position, i
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if from and (i == finger or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - from
			frame.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i == finger or i.UserInputType == Enum.UserInputType.MouseButton1 then from = nil end
	end)
end
drag(header)

-- mode switch: two pill buttons, the active one lit
local modeRow = Instance.new("Frame")
modeRow.Size = UDim2.new(1, 0, 0, 34)
modeRow.BackgroundTransparency = 1
modeRow.LayoutOrder = 1
modeRow.Parent = frame
local modeLayout = Instance.new("UIListLayout", modeRow)
modeLayout.FillDirection = Enum.FillDirection.Horizontal
modeLayout.Padding = UDim.new(0, 6)

local modeBtns = {}
for _, m in ipairs(MODES) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1 / #MODES, -4, 1, 0)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.AutoButtonColor = false
	b.Text = m.label
	b.Parent = modeRow
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	modeBtns[m.id] = b
end

local function findMode(id)
	for _, m in ipairs(MODES) do if m.id == id then return m end end
	return MODES[1]
end

local function paintMode()
	for _, m in ipairs(MODES) do
		local on = m.id == mode
		local b = modeBtns[m.id]
		b.BackgroundColor3 = on and m.color or PALETTE.dim
		b.TextColor3 = on and Color3.new(0, 0, 0) or PALETTE.sub
	end
	title.Text = findMode(mode).title
end
paintMode()

local function farmScript() return findMode(mode).script end
local function stopFarm()
	for _, m in ipairs(MODES) do env[m.env] = nil end
end
local function isRunning()
	for _, m in ipairs(MODES) do if env[m.env] ~= nil then return true end end
	return false
end

local button -- forward-declared START/STOP button, painted below
local function paintButton()
	local on = isRunning()
	button.Text = on and "⏹ STOP" or "▶ START"
	button.BackgroundColor3 = on and PALETTE.bad or PALETTE.good
end

local function setMode(newMode)
	if mode == newMode then return end
	local wasRunning = isRunning()
	stopFarm()
	mode = newMode
	fset("pizza_mode.txt", mode)
	paintMode()
	if wasRunning then
		task.wait(0.1)
		fset("pizza_fly.txt", "0") -- flying and farming don't mix
		loadstring(game:HttpGet(BASE .. farmScript()))()
	end
	paintButton()
end
for _, m in ipairs(MODES) do
	modeBtns[m.id].Activated:Connect(function() setMode(m.id) end)
end

-- big start/stop button
button = Instance.new("TextButton")
button.Size = UDim2.new(1, 0, 0, 44)
button.Font = Enum.Font.GothamBold
button.TextSize = 18
button.TextColor3 = Color3.new(1, 1, 1)
button.AutoButtonColor = false
button.LayoutOrder = 2
button.Parent = frame
Instance.new("UICorner", button).CornerRadius = UDim.new(0, 10)
paintButton()

button.Activated:Connect(function()
	if isRunning() then
		stopFarm()
		fset("pizza_off.txt", "1")
	else
		fset("pizza_off.txt", "0")
		fset("pizza_fly.txt", "0") -- flying and farming don't mix
		loadstring(game:HttpGet(BASE .. farmScript()))()
	end
	paintButton()
end)

-- session earned
local earned = Instance.new("TextLabel")
earned.Size = UDim2.new(1, 0, 0, 20)
earned.BackgroundTransparency = 1
earned.Font = Enum.Font.Gotham
earned.TextSize = 14
earned.TextColor3 = PALETTE.sub
earned.LayoutOrder = 3
earned.Parent = frame

-- divider
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, 0, 0, 1)
divider.BackgroundColor3 = PALETTE.dim
divider.BorderSizePixel = 0
divider.LayoutOrder = 4
divider.Parent = frame

-- toggle switch rows (power-save, blackout)
local function makeToggle(order, label, path, defaultOn, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundTransparency = 1
	row.LayoutOrder = order
	row.Parent = frame

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, -54, 1, 0)
	text.BackgroundTransparency = 1
	text.Text = label
	text.Font = Enum.Font.Gotham
	text.TextSize = 14
	text.TextColor3 = PALETTE.text
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Parent = row

	local switch = Instance.new("TextButton")
	switch.Size = UDim2.fromOffset(44, 24)
	switch.Position = UDim2.new(1, -44, 0.5, -12)
	switch.AutoButtonColor = false
	switch.Text = ""
	switch.Parent = row
	Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(20, 20)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = switch
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = fget(path, defaultOn and "1" or "0") == "1"
	local function paint(animate)
		switch.BackgroundColor3 = state and PALETTE.good or PALETTE.dim
		local goal = { Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) }
		if animate then
			TweenService:Create(knob, TweenInfo.new(0.15), goal):Play()
		else
			knob.Position = goal.Position
		end
	end
	paint(false)

	switch.Activated:Connect(function()
		state = not state
		fset(path, state and "1" or "0")
		paint(true)
		if onChange then onChange(state) end
	end)
	return row
end

makeToggle(5, "⚡ Power-save", "pizza_powersave.txt", true)
makeToggle(6, "⬛ Blackout", "pizza_blackout.txt", false)
makeToggle(7, "🛸 Fly", "pizza_fly.txt", false, function(on)
	if on then
		stopFarm()
		paintButton()
		pcall(function() loadstring(game:HttpGet(BASE .. "pizza_fly.lua"))() end)
	end
end)

-- keep earned text and button state current (e.g. if something else stops the farm)
task.spawn(function()
	while gui.Parent do
		paintButton()
		local plr = game.Players.LocalPlayer
		if env.PizzaFlyStatus then
			earned.Text = "🛸 " .. env.PizzaFlyStatus
		elseif mode == "xp" then
			local status = env.XpFarmStatus
			earned.Text = (status and env.XpFarm and (status .. "  ·  ") or "") .. "Session XP: +" .. tostring(plr:GetAttribute("UB_ExpSession") or 0)
		else
			earned.Text = "Session earned: $" .. tostring(plr:GetAttribute("UB_EarnedSession") or 0)
		end
		task.wait(0.5)
	end
end)
