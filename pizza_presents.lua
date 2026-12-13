-- Winter event present farm. Teleports to every present on the map, one after
-- another, forever (more spawn in over time). Stop with the panel STOP button.
local env = getgenv and getgenv() or _G
local run = {}
env.PresentsFarm = run
local plr = game:GetService("Players").LocalPlayer
local folder = workspace:WaitForChild("UB_EventPickups")

local function alive() return env.PresentsFarm == run end

local function tp(pos)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then hum.Sit = false end
	char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 0)))
	root.AssemblyLinearVelocity = Vector3.zero
end

task.spawn(function()
	while alive() do
		local list = folder:GetChildren()
		if #list == 0 then
			task.wait(1)
		end
		for _, present in ipairs(list) do
			if not alive() then break end
			if present.Parent and present:IsA("Model") then
				local ok, pos = pcall(function() return present:GetPivot().Position end)
				if ok then
					tp(pos)
					local t0 = os.clock()
					repeat task.wait(0.05) until not present.Parent or os.clock() - t0 > 0.35 or not alive()
				end
			end
		end
		task.wait(0.1) -- let more presents spawn in before looping again
	end
end)
