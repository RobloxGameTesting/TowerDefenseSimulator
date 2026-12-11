local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cutscenes = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Cutscenes)
local React = require(ReplicatedStorage.Shared.UI.React)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement

return function()
	local visible, v = useViewEnabled("Cutscenes")

	return createElement(Cutscenes, {
		Visible = visible,
		Close = function()
			v("Hotbar")
		end
	})
end