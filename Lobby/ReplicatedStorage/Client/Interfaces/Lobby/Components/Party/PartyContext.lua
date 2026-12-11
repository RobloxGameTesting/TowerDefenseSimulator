local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

return React.createContext({
	host = nil,
	isHost = false,
	hostLevel = 1,
	players = {},
	invited = {},
	invites = {},
	parties = {},
	partyParams = {
		partyLocked = true,
		maximumLevel = 1000,
		maxPlayers = 4,
		membersCanInvite = false,
		minimumLevel = 0
	},
	playerSearchText = "",
	settingsVisible = false,
	createParty = function() end,
	leaveParty = function() end,
	invitePlayer = function() end,
	setView = function() end,
	onUpdateSettingsCallback = function() end,
	onKickCallback = function() end,
	acceptInvite = function() end,
	denyInvite = function() end,
	joinParty = function() end
})