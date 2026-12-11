local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local useVIP = require(script.Parent.useVIP)

local function useLoadoutSlots()
	if useVIP() then
		return SharedGameConstants.MAX_VIP_LOADOUT_SLOTS
	end

	return SharedGameConstants.MAX_LOADOUT_SLOTS
end

return useLoadoutSlots