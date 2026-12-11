local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useContext = React.useContext
local useEffect = React.useEffect
local useBinding = React.useBinding

return function(p)
	local v = useContext(PartyContext)
	local visible, v2 = useBinding(v.isHost)

	useEffect(function()
		v2(v.isHost)
	end, { v.isHost })

	return createElement(Button, {
		BackgroundIcon = "rbxassetid://17012766194",
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromOffset(368, 43),
		Color = Color3.new(1, 1, 1),
		Visible = visible,
		Clicked = function()
			p.updateSettingsVisible(not p.settingsVisible:getValue())
		end
	})
end