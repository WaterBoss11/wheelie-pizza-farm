-- Posts your own stats to Discord every 5 minutes as a rich embed. Off unless
-- you create pizza_webhook.txt in your executor's workspace with your webhook URL.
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

-- rank on the game's own Cash|All leaderboard, searching for our UserId
local function cashRank()
	local ok, value = pcall(function()
		return game.ReplicatedStorage.LeaderboardData["Cash|All"].Value
	end)
	if not ok then return nil end
	local ok2, data = pcall(Http.JSONDecode, Http, value)
	if not (ok2 and data and data.r) then return nil end
	for i, row in ipairs(data.r) do
		if row[1] == plr.UserId then return i, #data.r end
	end
	return nil, #data.r
end

task.spawn(function()
	while true do
		local secs = os.time() - started
		local h, m = math.floor(secs / 3600), math.floor(secs / 60) % 60
		local rank, outOf = cashRank()
		local rankText = rank and ("**#%d** of %d"):format(rank, outOf) or (outOf and ("Outside top %d"):format(outOf) or "Unranked")
		local on = env.PizzaFarm ~= nil
		local ok, res = pcall(send, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = Http:JSONEncode({
				username = "Pizza Farm",
				embeds = { {
					author = { name = plr.Name .. (plr.DisplayName ~= plr.Name and (" (" .. plr.DisplayName .. ")") or "") },
					title = (on and "🍕 Farming" or "⏸️ Stopped") .. " — Wheelie Life",
					color = on and 0x43B581 or 0xED4245,
					thumbnail = { url = ("https://www.roblox.com/headshot-thumbnail/image?userId=%d&width=150&height=150&format=png"):format(plr.UserId) },
					fields = {
						{ name = "💰 Money", value = "$" .. commas(money.Value), inline = true },
						{ name = "📈 Earned this session", value = "$" .. commas(plr:GetAttribute("UB_EarnedSession") or 0), inline = true },
						{ name = "🏆 Cash leaderboard", value = rankText, inline = true },
						{ name = "⏱️ Time farming", value = ("%dh %dm"):format(h, m), inline = true },
					},
					footer = { text = "Updates every 5 minutes" },
					timestamp = DateTime.now():ToIsoDate(),
				} },
			}),
		})
		if not ok or (res and res.StatusCode and res.StatusCode >= 300) then
			warn("Pizza stats: Discord update failed")
		end
		task.wait(300)
	end
end)
