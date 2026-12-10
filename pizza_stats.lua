-- Posts your own stats to Discord every 5 minutes. Off unless you create
-- pizza_webhook.txt in your executor's workspace containing your webhook URL.
local env = getgenv and getgenv() or _G
local send = request or http_request or (syn and syn.request)
if env.PizzaStats or not (send and isfile and readfile and isfile("pizza_webhook.txt")) then return end
env.PizzaStats = true
local url = readfile("pizza_webhook.txt"):gsub("%s+", "")
local Http = game:GetService("HttpService")
local plr = game:GetService("Players").LocalPlayer
local money = plr:WaitForChild("leaderstats"):WaitForChild("Money")
local started = os.time()

local function commas(n)
	local s = tostring(math.floor(n))
	repeat local count; s, count = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until count == 0
	return s
end

task.spawn(function()
	while true do
		local mins = math.floor((os.time() - started) / 60)
		local text = ("**%s** | farm %s\nMoney: $%s\nEarned this session: $%s\nTime: %dh %dm"):format(
			plr.Name, env.PizzaFarm and "on" or "off", commas(money.Value),
			commas(plr:GetAttribute("UB_EarnedSession") or 0), math.floor(mins / 60), mins % 60)
		local ok, res = pcall(send, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = Http:JSONEncode({ content = text }),
		})
		if not ok or (res and res.StatusCode >= 300) then
			warn("Pizza stats: Discord update failed")
		end
		task.wait(300)
	end
end)
