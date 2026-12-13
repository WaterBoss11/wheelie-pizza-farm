-- Fly your bike through the sky holding a wheelie pitch, steering live with A/D (W/S nudge height).
-- You stay seated the whole time so the bike comes with you. Toggle from the panel's Fly switch,
-- or by hand: writefile("pizza_fly.txt", "1" or "0"). Needs you to already be on your bike.
local env = getgenv and getgenv() or _G
local run = {}
env.PizzaFlyRun = run -- reloading replaces this, which stops any earlier copy of this loop
local function alive() return env.PizzaFlyRun == run end

local plr = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")

local TICK = 0.03 -- fixed step: a real measured dt from a frame hitch is what was breaking the seat
local PITCH_DEG = 32 -- positive = nose up (wheelie lean), tuned live
local SPEED = 70 -- studs/sec cruising forward speed
local CLIMB_SPEED = 25 -- studs/sec while climbing to cruise height
local CRUISE_HEIGHT = 55 -- studs above the point you took off from
local TURN_RATE = math.rad(90) -- radians/sec steering with A/D

local function fget(path, default)
	local ok, v = pcall(function() return isfile and isfile(path) and readfile(path):gsub("%s+", "") end)
	return (ok and v and v ~= "" and v) or default
end

local wantOn = false -- updated by a slow poller below; the per-frame loop never touches disk
local flying = false
local heading, y, startY
local bike

local function getBike()
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat then return nil end
	return seat:FindFirstAncestorOfClass("Model") or seat.Parent
end

local function startFlight()
	bike = getBike()
	if not bike then
		env.PizzaFlyStatus = "Get on your bike to fly!"
		return false
	end
	env.PizzaFarm, env.PresentsFarm, env.XpFarm = nil, nil, nil -- flying and farming don't mix
	local pivot = bike:GetPivot()
	local look = pivot.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	heading = (look.Magnitude > 0.01 and look or Vector3.new(0, 0, -1)).Unit
	startY = pivot.Position.Y
	y = startY
	env.PizzaFlyStatus = nil
	flying = true
	return true
end

local function land()
	flying = false
	if bike and bike.Parent then
		local pivot = bike:GetPivot()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { bike, plr.Character }
		local hit = workspace:Raycast(pivot.Position, Vector3.new(0, -2000, 0), params)
		local groundY = (hit and hit.Position.Y or (startY or pivot.Position.Y - 20)) + 3
		local flat = Vector3.new((heading or pivot.LookVector).X, 0, (heading or pivot.LookVector).Z)
		if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
		local pos = Vector3.new(pivot.Position.X, groundY, pivot.Position.Z)
		bike:PivotTo(CFrame.lookAt(pos, pos + flat.Unit, Vector3.new(0, 1, 0)))
		local pp = bike.PrimaryPart or bike:FindFirstChildWhichIsA("VehicleSeat", true)
		if pp then
			pp.AssemblyLinearVelocity = Vector3.zero
			pp.AssemblyAngularVelocity = Vector3.zero
		end
	end
	bike = nil
end

local function tick(dt)
	if wantOn and not flying then
		startFlight()
	elseif not wantOn and flying then
		land()
	end
	if not flying then return end

	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or not hum.SeatPart or not bike or not bike.Parent then
		flying = false
		bike = nil
		return
	end

	local turn = (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
	if turn ~= 0 then
		heading = CFrame.Angles(0, -turn * TURN_RATE * dt, 0) * heading
		heading = Vector3.new(heading.X, 0, heading.Z).Unit
	end

	local climb = (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
	local targetY = startY + CRUISE_HEIGHT + climb * 20
	y = y < targetY and math.min(targetY, y + CLIMB_SPEED * dt) or math.max(targetY, y - CLIMB_SPEED * dt)

	local pivot = bike:GetPivot()
	-- rise straight up first (nothing to crash into going nose-up in place), only fly forward
	-- once clear of the takeoff spot -- otherwise a nearby wall clips you mid-climb and the
	-- game ejects you from the seat
	local stillClimbing = y < startY + CRUISE_HEIGHT - 1
	local pos = stillClimbing and pivot.Position or (pivot.Position + heading * SPEED * dt)
	pos = Vector3.new(pos.X, y, pos.Z)
	local look = CFrame.lookAt(pos, pos + heading, Vector3.new(0, 1, 0))
	bike:PivotTo(look * CFrame.Angles(math.rad(PITCH_DEG), 0, 0))

	local pp = bike.PrimaryPart or hum.SeatPart
	if pp then
		pp.AssemblyLinearVelocity = Vector3.zero
		pp.AssemblyAngularVelocity = Vector3.zero
	end
end

task.spawn(function()
	while alive() do
		tick(TICK)
		task.wait(TICK)
	end
	if flying then land() end
end)

-- slow poller: keeps all file I/O off the per-tick hot path
task.spawn(function()
	while alive() do
		wantOn = fget("pizza_fly.txt", "0") == "1"
		task.wait(0.2)
	end
end)
