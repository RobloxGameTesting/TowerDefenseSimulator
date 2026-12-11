local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)

local modules = {
	["Private"] = require(script.Private),
	Sergeant = require(script.Sergeant),
	Lieutenant = require(script.Lieutenant),
	Major = require(script.Major),
	General = require(script.General)
}

return function(instance, parent)
	local pvpRankIcon = parent:FindFirstChild("PVPRankIcon")

	if pvpRankIcon then
		pvpRankIcon:Destroy()
	end

	local rank = instance:FindFirstChild("Rank")

	if not (rank and rank:IsA("IntValue")) then
		return nil
	end

	local v = PVPConstants.RANK_DATA[tostring(rank.Value)]

	if v and v.Name then
		local v2 = modules[v.Name:split(" ")[1]]

		if v2 then
			local pvpRankIcon2 = v2[1]:Clone()
			pvpRankIcon2.Name = "PVPRankIcon"
			pvpRankIcon2.Parent = parent
			return pvpRankIcon2
		end
	end

	return nil
end