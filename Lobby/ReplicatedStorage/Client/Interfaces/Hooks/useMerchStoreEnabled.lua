local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local usePolicies = require(Hooks.usePolicies)

local function useMerchStoreEnabled(): boolean
	local v, v2 = usePolicies()

	if not v and v2.IsEligibleToPurchaseCommerceProduct then
		return true
	end

	return false
end

return useMerchStoreEnabled