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
local lastEarned, lastTime = plr:GetAttribute("UB_EarnedSession") or 0, os.time()

local function commas(n)
	local s = tostring(math.floor(n))
	repeat local count; s, count = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until count == 0
	return s
end

local function bar(frac, width)
	frac = math.clamp(frac, 0, 1)
	local filled = math.floor(frac * width + 0.5)
	return ("▰"):rep(filled) .. ("▱"):rep(width - filled)
end

-- rank on the game's own Cash|All leaderboard, searching for our UserId,
-- and how far behind the next rank up (so we can show a progress bar)
local function cashRank()
	local ok, value = pcall(function()
		return game.ReplicatedStorage.LeaderboardData["Cash|All"].Value
	end)
	if not ok then return nil end
	local ok2, data = pcall(Http.JSONDecode, Http, value)
	if not (ok2 and data and data.r) then return nil end
	local total = #data.r
	for i, row in ipairs(data.r) do
		if row[1] == plr.UserId then
			local gap, mine = nil, tonumber((row[3] or ""):gsub("[^%d]", ""))
			if data.r[i - 1] and mine then
				local ahead = tonumber((data.r[i - 1][3] or ""):gsub("[^%d]", ""))
				if ahead then gap = ahead - mine end
			end
			return i, total, gap
		end
	end
	return nil, total
end

task.spawn(function()
	while true do
		local now = os.time()
		local secs = now - started
		local h, m = math.floor(secs / 3600), math.floor(secs / 60) % 60
		local earned = plr:GetAttribute("UB_EarnedSession") or 0
		local perMin = (now > lastTime) and math.floor((earned - lastEarned) / ((now - lastTime) / 60) + 0.5) or 0
		lastEarned, lastTime = earned, now

		local rank, outOf, gap = cashRank()
		local rankText
		if rank then
			rankText = ("**#%d** / %d\n%s"):format(rank, outOf, bar(1 - (rank - 1) / math.max(outOf - 1, 1), 10))
			if gap and gap > 0 then rankText ..= ("\n$%s to #%d"):format(commas(gap), rank - 1) end
		else
			rankText = outOf and ("Outside top %d"):format(outOf) or "Unranked"
		end

		local on = env.PizzaFarm ~= nil
		local ok, res = pcall(send, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = Http:JSONEncode({
				username = "Pizza Farm",
				avatar_url = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. plr.UserId .. "&width=150&height=150&format=png",
				embeds = { {
					author = {
						name = plr.Name .. (plr.DisplayName ~= plr.Name and (" (" .. plr.DisplayName .. ")") or ""),
						icon_url = ("https://www.roblox.com/headshot-thumbnail/image?userId=%d&width=150&height=150&format=png"):format(plr.UserId),
					},
					title = (on and "🍕 Farming pizzas — Wheelie Life" or "⏸️ Farm stopped — Wheelie Life"),
					color = on and 0x57F287 or 0xED4245,
					fields = {
						{ name = "💰 Money", value = "$" .. commas(money.Value), inline = true },
						{ name = "📈 This session", value = "$" .. commas(earned), inline = true },
						{ name = "⚡ Rate", value = commas(perMin) .. "/min", inline = true },
						{ name = "🏆 Cash leaderboard", value = rankText, inline = true },
						{ name = "⏱️ Time farming", value = ("%dh %02dm"):format(h, m), inline = true },
					},
					thumbnail = { url = ("https://www.roblox.com/headshot-thumbnail/image?userId=%d&width=150&height=150&format=png"):format(plr.UserId) },
					footer = { text = "Wheelie Life pizza farm · updates every 5 minutes" },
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
