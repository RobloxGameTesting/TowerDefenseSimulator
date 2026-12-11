local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local useCharmSelector = require(script.Parent.useCharmSelector)

local function useUserSetting(p: string, p2)
	return useCharmSelector(SettingsStore.getState, function(p3)
		local Game = p3.Game
		return Game and Game[p] or p2
	end, { p, p2 })
end

return useUserSetting