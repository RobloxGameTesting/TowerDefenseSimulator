local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

local function setTitle(p) -- 1 equivalent call inferred from this helper
	if p.players and p.players[1] then
		return `{p.players[1].DisplayName}'s Party ({#p.players}/{p.partyParams.maxPlayers})`
	end

	return ""
end

return function()
	return createElement(TextLabel, {
		FontWeight = "Heavy",
		Text = setTitle(React.useContext(PartyContext)), -- inferred equivalent call
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromOffset(345, 20),
		Position = UDim2.fromScale(0, 0.07),
		AnchorPoint = Vector2.zero,
		StrokeThickness = 2,
		StrokeTransparency = 0.5
	})
end