local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party
local Host = require(Party.PlayerParty.Host)
local HostSettings = require(Party.PlayerParty.HostSettings)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local PartyMembers = require(Party.PlayerParty.PartyMembers)
local PartyTitle = require(Party.PlayerParty.PartyTitle)
local ServerList = require(Party.PlayerSearch.ServerList)
local SettingsIcon = require(Party.PlayerParty.SettingsIcon)

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useContext = React.useContext

return function(p)
	local v = useContext(PartyContext)

	local visible, v2 = useBinding(v.currentWindow == "CurrentParty")
	local v3, updateSettingsVisible = useBinding(v.settingsVisible)

	useEffect(function()
		updateSettingsVisible(v.settingsVisible)
		v2(v.currentWindow == "CurrentParty")
	end, { v.settingsVisible, v.currentWindow })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(0, 896, 1, 0),
		Visible = p.currentWindow:map(function(p2): boolean
			return p2 == "CurrentParty"
		end)
	}, {
		host = createElement(Host, { visible = visible }),
		hostSettings = createElement(HostSettings, { visible = v3 }),
		partyMembers = createElement(PartyMembers),
		partyTitle = createElement(PartyTitle),
		serverList = createElement(ServerList, { settingsVisible = v3, players = p.players }),
		settingsIcon = createElement(SettingsIcon, {
			updateSettingsVisible = updateSettingsVisible,
			settingsVisible = v3
		})
	})
end