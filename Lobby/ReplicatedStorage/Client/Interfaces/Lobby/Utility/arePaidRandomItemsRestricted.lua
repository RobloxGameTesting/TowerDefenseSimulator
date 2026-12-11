local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Client.Controllers.Shared
local Modules = ReplicatedStorage.Shared.Modules

local FFlagController = require(Shared.FFlagController)
local UserPolicies = require(Modules.UserPolicies)

local LocalPlayer = Players.LocalPlayer

local v = FFlagController.get("policies.paid_random_items_restricted_ids", {})

local function isFlaggedUser(userId: number): boolean -- 1 equivalent call inferred from this helper
	for _, v2 in v() do
		if tonumber(v2) == userId then
			return true
		end
	end

	return false
end

return function(): boolean
	if isFlaggedUser(LocalPlayer.UserId) then -- inferred equivalent call
		return true
	end

	local v2, v3 = UserPolicies(LocalPlayer):await()

	if v2 then
		return v3.ArePaidRandomItemsRestricted == true
	end

	warn("Unable to resolve user policies; defaulting to restricted")
	return true
end