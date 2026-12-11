local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

require(script.Parent.MatchmakingModel)

local channel = NewNetwork.Channel("Chapters")
local rewards = {}

local function normalizeRewards(items)
	local rewards2 = {}

	for k, item in items do
		local name = item.Name
		local kind = item.Type

		if not (type(name) == "string" and name ~= "" and type(kind) == "string") then
			continue
		end

		local name2 = kind == "Experience" and "EXP" or name
		local rarity

		if type(item.Rarity) == "string" then
			rarity = item.Rarity
		end

		rewards2[#rewards2 + 1] = {
			guaranteed = item.Guaranteed == true,
			id = `{kind}:{name2}:{rarity or "Guaranteed"}:{k}`,
			name = name2,
			rarity = rarity,
			rewardType = kind
		}
	end

	return rewards2
end

return {
	load = function(p: number, p2: number)
		local formatted = `{p}:{p2}`
		local v = rewards[formatted]

		if v then
			return v
		end

		local v2 = channel:invokeServer("GetMissionRewards", p, p2)

		if type(v2) ~= "table" then
			error(`Mission rewards were unavailable for chapter {p}, mission {p2}`)
		end

		local rewards2 = normalizeRewards(v2)
		rewards[formatted] = rewards2

		return rewards2
	end
}