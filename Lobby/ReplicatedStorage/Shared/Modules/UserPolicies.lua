local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Types.PromiseTypes)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = {}
local v2 = {}

local _ = {
	ArePaidRandomItemsRestricted = true,
	AllowedExternalLinkReferences = {},
	IsEligibleToPurchaseSubscription = false
}

Players.PlayerRemoving:Connect(function(player)
	v[player] = nil
end)

return function(p)
	if RunService:IsClient() and p ~= Players.LocalPlayer then
		return TypedPromise.reject("Can only get policies for the current player on the client")
	end

	if v[p] then
		return TypedPromise.resolve(v[p])
	end

	local v3 = TypedPromise.new(function(callback, callback2)
		local success, result = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(p)
		end)

		if not success then
			callback2(result)

			return
		end

		v[p] = result
		callback(result)
	end)

	v3:finally(function()
		v2[p] = nil
	end)

	v2[p] = v3
	return v3
end