local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local Settings = require(ReplicatedStorage.Client.Interfaces.Components.Settings)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(_)
	local visible, v = useViewEnabled("Settings")
	return createElement(Settings, {
		Visible = visible,
		Close = function()
			v("Hotbar")
		end,
		Settings = useCharmSelector(SettingsStore.getState, function(p)
			return p.Game
		end),
		UpdateSetting = function(p, p2)
			SettingsStore.setGameSetting(p, p2)
		end
	})
end