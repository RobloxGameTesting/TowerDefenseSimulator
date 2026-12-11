local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local InviteContainer = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.Invites.InviteContainer)
local Party = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local PartyController = require(ReplicatedStorage.Client.Controllers.Lobby.PartyController)
local PartyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.PartyStore)
local React = require(ReplicatedStorage.Shared.UI.React)

local useCharmSelector = require(Hooks.useCharmSelector)
local useMediaQuery = require(Hooks.useMediaQuery)
local usePlayerValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerValue)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)
local useScale = require(Hooks.useScale)
local useView = require(Hooks.useView)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

local memo = React.memo(function(p)
	local scale = useScale(1.5)
	local state, setState = useState(Players:GetPlayers())

	usePooledEvent(Players.PlayerAdded, function(_)
		setState(Players:GetPlayers())
	end)

	usePooledEvent(Players.PlayerRemoving, function(_)
		setState(Players:GetPlayers())
	end)

	return createElement(React.Fragment, {}, {
		party = createElement(Party, {
			visible = p.currentView:map(function(p2): boolean
				return p2 == "Party"
			end),
			scale = scale,
			players = state,
			friends = p.friends
		})
	})
end, function(p, p2): boolean
	return p.currentView:getValue() == p2.currentView:getValue()
end)

local memo2 = React.memo(function(p)
	local scale = useScale(1.5)
	return createElement(InviteContainer, {
		invites = p.invites,
		isMobile = p.isMobile,
		scale = scale
	})
end, function(p, p2): boolean
	return p.invites == p2.invites
end)

return function()
	if workspace.Type.Value ~= "Lobby" then
		return nil
	end

	local invites = useCharmSelector(PartyStore.getState, function(p)
		return p.invites
	end)

	local parties = useCharmSelector(PartyStore.getState, function(p)
		return p.parties
	end)

	local v = useCharmSelector(PartyStore.getState, function(p)
		return p.party
	end)

	local friends = useCharmSelector(PartyStore.getState, function(p)
		return p.friends
	end)

	local state, setState = useState(nil)
	local currentView, v2 = useView(true)
	local v3 = useMediaQuery("large", true)

	local hostLevel = usePlayerValue("Level", v and v.players and v.players[1], 0)

	return createElement(PartyContext.Provider, {
		value = useMemo(function()
			local host

			if v and v.players then
				host = v.players[1]
			end

			local isHost

			if v and v.players then
				isHost = v.players[1] == Players.LocalPlayer
			else
				isHost = false
			end

			return {
				host = host,
				isHost = isHost,
				hostLevel = hostLevel,
				players = not (v and v.players) and {} or v.players,
				invited = not state and {} or state,
				invites = invites,
				parties = parties,
				friends = friends,
				partyParams = v and v.partyParams or {
					partyLocked = true,
					maximumLevel = 1000,
					maxPlayers = 4,
					membersCanInvite = false,
					minimumLevel = 0
				},
				playerSearchText = "",
				settingsVisible = false,
				currentWindow = v and "CurrentParty" or "PartySearch",
				createParty = function()
					local party = PartyController:createParty()

					if not party then
						return
					end

					setState(party.invited)
				end,
				leaveParty = function()
					PartyController:leaveParty()
				end,
				invitePlayer = function(self)
					if typeof(self) ~= "Instance" then
						PartyController:inviteFriend(self)

						return
					end

					local invitePlayer = PartyController:invitePlayer(self)

					if not invitePlayer then
						return
					end

					setState(invitePlayer)
				end,
				setView = function(p: string)
					v2(p)
				end,
				onUpdateSettingsCallback = function(p: string, p2)
					PartyController:updateSetting(p, p2)
				end,
				onKickCallback = function(p)
					PartyController:kickPlayer(p)
				end,
				acceptInvite = function(self)
					local acceptInvite, v4 = PartyController:acceptInvite(self)

					if not acceptInvite then
						return
					end

					setState(v4.invited)
				end,
				denyInvite = function(p)
					PartyController:declineInvite(p)
				end,
				joinParty = function(self)
					PartyController:joinParty(self)
				end
			}
		end, { invites, v, state, parties, hostLevel, friends })
	}, {
		party = createElement(memo, { currentView = currentView, friends = friends }),
		invites = createElement(memo2, {
			invites = invites,
			isMobile = not v3:getValue()
		})
	})
end