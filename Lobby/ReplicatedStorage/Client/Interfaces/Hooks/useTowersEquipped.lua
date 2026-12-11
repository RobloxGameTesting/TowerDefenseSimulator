local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local useCache = require(Hooks.useCache)
local useGameStateValue = require(Hooks.useGameStateValue)

local function useTowersEquipped(flag: boolean?)
	local v = useGameStateValue("GameMode", "") == "PVP"

	return useCache((flag or v) and "Equipped.PVPTroops" or "Equipped.Troops", {})
end

return useTowersEquipped