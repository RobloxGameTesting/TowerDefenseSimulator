local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	local v = React.useContext(PartyContext)

	return createElement(Button, {
		Position = UDim2.fromScale(0.9, 0.5),
		Size = UDim2.fromOffset(40, 40),
		Color = Color3.fromRGB(247, 63, 66),
		Text = "X",
		TextScaled = true,
		TextStrokeColor = Color3.new(0, 0, 0),
		TextAutomaticSize = Enum.AutomaticSize.X,
		TextStrokeTransparency = 0,
		Clicked = function()
			if p.kickPlayer then
				v.onKickCallback(p.kickPlayer)
			end
		end
	})
end