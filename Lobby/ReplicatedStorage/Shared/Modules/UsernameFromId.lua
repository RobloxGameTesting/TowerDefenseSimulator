local Players = game:GetService("Players")

local v = {}

local function getUsernameFromId(p: number, flag: boolean?)
	local playerByUserId = Players:GetPlayerByUserId(p)

	if playerByUserId then
		return playerByUserId.Name
	end

	local v2 = v[p]
	local now = os.time()

	if v2 then
		v2.lastRead = now
		return v2.username
	end

	local success, result = pcall(function()
		return Players:GetNameFromUserIdAsync((tonumber(p)))
	end)

	if not success then
		return ""
	end

	if flag then
		return result
	end

	v[p] = { lastRead = now, username = result }

	return result
end

Players.PlayerRemoving:Connect(function(player)
	v[player.UserId] = nil
end)

task.spawn(function()
	while true do
		local now = os.time()
		local v2 = {}

		for k, v3 in v do
			if now - v3.lastRead > 300 then
				table.insert(v2, k)
			end
		end

		for _, v3 in v2 do
			v[v3] = nil
		end

		task.wait(60)
	end
end)

return getUsernameFromId