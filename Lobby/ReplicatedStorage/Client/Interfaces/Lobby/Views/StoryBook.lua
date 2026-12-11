local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local StoryBook = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.StoryBook)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement

return function()
	local visible, v = useViewEnabled("StoryBook")

	return createElement(StoryBook, {
		Visible = visible,
		Close = function()
			v("Hotbar")
		end
	})
end