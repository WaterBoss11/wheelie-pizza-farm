-- Wheelie Life pizza autofarm. Stop with the panel STOP button
local env = getgenv and getgenv() or _G
local run = {}
env.PizzaFarm = run
local plr = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.PackageJob
local Http = game:GetService("HttpService")
-- fixed position: the circle model unloads when you are far away
local PICKUP = Vector3.new(-21400, 1.48, -8307)

local function alive() return env.PizzaFarm == run end
local function carrying() return plr:GetAttribute("UB_PkgState") == "carry" end

local function tp(pos)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then hum.Sit = false end
	char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 0)))
	root.AssemblyLinearVelocity = Vector3.zero
end

-- stay on a spot until done() is true or time runs out
local function hold(pos, secs, done)
	local t = os.clock()
	repeat tp(pos) task.wait(0.03) until done() or os.clock() - t > secs or not alive()
	return done()
end

local COOLDOWN = 3.05 -- the game's wait between jobs
local ended = 0
if env.PizzaConn then env.PizzaConn:Disconnect() end
env.PizzaConn = remote.OnClientEvent:Connect(function(kind, data)
	if alive() and kind == "offer" and data and data.job == "pizza" then
		remote:FireServer("accept", "pizza")
	elseif kind == "end" then
		ended = os.clock()
	end
end)

task.spawn(function()
	while alive() do
		if carrying() then
			local ok, stops = pcall(Http.JSONDecode, Http, plr:GetAttribute("UB_PkgStops") or "[]")
			for _, s in ipairs(ok and stops or {}) do
				if not (alive() and carrying()) then break end
				local before = plr:GetAttribute("UB_PkgStops")
				hold(Vector3.new(s.x, s.y or 3, s.z), 1.5, function()
					return plr:GetAttribute("UB_PkgStops") ~= before or not carrying()
				end)
			end
		elseif os.clock() - ended < COOLDOWN then
			tp(PICKUP + Vector3.new(100, 0, 0)) -- wait outside the circle
		elseif not hold(PICKUP, 0.6, carrying) then
			hold(PICKUP + Vector3.new(100, 0, 0), 0.15, carrying) -- missed, step out and back in
		end
		task.wait()
	end
end)
