-- Fly through the sky holding a wheelie pitch, steering live with A/D (W/S nudge height).
-- Toggle from the panel's Fly switch, or by hand: writefile("pizza_fly.txt", "1" or "0").
local env = getgenv and getgenv() or _G
local run = {}
env.PizzaFlyRun = run -- reloading replaces this, which stops any earlier copy of this loop
local function alive() return env.PizzaFlyRun == run end

local plr = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")

local PITCH_DEG = 32 -- positive = nose up (wheelie lean), tuned live
local SPEED = 70 -- studs/sec cruising forward speed
local CLIMB_SPEED = 25 -- studs/sec while climbing to cruise height
local CRUISE_HEIGHT = 55 -- studs above the point you took off from
local TURN_RATE = math.rad(90) -- radians/sec steering with A/D

local function fget(path, default)
	local ok, v = pcall(function() return isfile and isfile(path) and readfile(path):gsub("%s+", "") end)
	return (ok and v and v ~= "" and v) or default
end
local function wanted() return fget("pizza_fly.txt", "0") == "1" end

local flying = false
local heading, y, startY

local function startFlight()
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return false end
	env.PizzaFarm, env.PresentsFarm, env.XpFarm = nil, nil, nil -- flying and farming don't mix
	if hum.SeatPart then pcall(function() hum.Sit = false end) end
	hum.PlatformStand = true
	local look = root.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	heading = (look.Magnitude > 0.01 and look or Vector3.new(0, 0, -1)).Unit
	startY = root.Position.Y
	y = startY
	flying = true
	return true
end

local function land()
	flying = false
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if root then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local hit = workspace:Raycast(root.Position, Vector3.new(0, -2000, 0), params)
		local groundY = (hit and hit.Position.Y or (startY or root.Position.Y - 20)) + 3
		local pos = root.Position
		char:PivotTo(CFrame.new(pos.X, groundY, pos.Z))
		root.AssemblyLinearVelocity = Vector3.zero
	end
	if hum then hum.PlatformStand = false end
end

task.spawn(function()
	while alive() do
		local on = wanted()
		if on and not flying then
			startFlight()
		elseif not on and flying then
			land()
		end

		if flying then
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not root or not hum or not char.Parent then
				flying = false
			else
				local dt = task.wait(0.03) or 0.03

				local turn = (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
				if turn ~= 0 then
					heading = CFrame.Angles(0, -turn * TURN_RATE * dt, 0) * heading
					heading = Vector3.new(heading.X, 0, heading.Z).Unit
				end

				local climb = (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
				local targetY = startY + CRUISE_HEIGHT + climb * 20
				y = y < targetY and math.min(targetY, y + CLIMB_SPEED * dt) or math.max(targetY, y - CLIMB_SPEED * dt)

				local pos = root.Position + heading * SPEED * dt
				pos = Vector3.new(pos.X, y, pos.Z)
				local look = CFrame.lookAt(pos, pos + heading, Vector3.new(0, 1, 0))
				char:PivotTo(look * CFrame.Angles(math.rad(PITCH_DEG), 0, 0))
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
		else
			task.wait(0.5)
		end
	end
	if flying then land() end
end)
