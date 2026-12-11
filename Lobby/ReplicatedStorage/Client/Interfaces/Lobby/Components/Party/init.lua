local ReplicatedStorage = game:GetService("ReplicatedStorage")

local party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local Background = require(party.Background)
local CreateLeaveButton = require(party.PlayerSearch.CreateLeaveButton)
local CurrentParty = require(party.PlayerParty.CurrentParty)
local InviteSearch = require(party.Invites.InviteSearch)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local PartyNav = require(party.TabBar.PartyNav)
local PartySearch = require(party.PartySearch.PartySearch)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useBinding = React.useBinding
local useContext = React.useContext
local useEffect = React.useEffect

return function(props)
	local v = useContext(PartyContext)
	local currentWindow, updateWindow = useBinding(v.currentWindow)

	useEffect(function()
		updateWindow(v.currentWindow)
	end, { v.currentWindow })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(1024, 512),
		Visible = props.visible
	}, {
		background = createElement(Background),
		currentParty = createElement(CurrentParty, {
			currentWindow = currentWindow,
			players = props.players,
			friends = v.friends
		}),
		inviteSearch = createElement(InviteSearch, { currentWindow = currentWindow }),
		createLeaveButton = createElement(CreateLeaveButton),
		partySearch = createElement(PartySearch, {
			visible = currentWindow:map(function(p): boolean
				return p == "PartySearch"
			end)
		}),
		tabs = createElement(PartyNav, { scale = props.scale, updateWindow = updateWindow }),
		uiScale = createElement("UIScale", { Scale = props.scale })
	})
end