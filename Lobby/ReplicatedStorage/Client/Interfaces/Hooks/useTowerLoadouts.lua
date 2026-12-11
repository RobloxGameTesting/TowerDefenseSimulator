local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)

local useCache = require(Hooks.useCache)
local useNetworkCall = require(Hooks.useNetworkCall)

local useCallback = React.useCallback

local function withErrorNotification(...)
	local v, v2 = ...

	if not v then
		Notification.Create({
			Text = v2 or "Error occurred while updating loadout.",
			Color = Color3.fromRGB(255, 0, 0)
		})
	end
end

local function useTowerLoadouts()
	local v = useCache("Equipped.Loadouts", {})
	local v2 = useNetworkCall("Inventory", true)

	return v, {
		update = useCallback(function(p: number)
			withErrorNotification(v2("Loadout", "save", p))
		end, {}),
		rename = useCallback(function(p: number, p2: string)
			withErrorNotification(v2("Loadout", "rename", p, p2))
		end, {}),
		override = useCallback(function(p: number)
			withErrorNotification(v2("Loadout", "override", p))
		end, {})
	}
end

return useTowerLoadouts