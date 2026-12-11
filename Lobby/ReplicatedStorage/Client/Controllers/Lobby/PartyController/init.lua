local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

require(script.types)

local Network = require(ReplicatedStorage.Shared.Modules.Network)

local PartyInviteAssetIds = require(ReplicatedStorage.Client.Controllers.Lobby.PartyController.PartyInviteAssetIds)
local PartyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.PartyStore)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local channel = Network.Channel("Party")

local LocalPlayer = Players.LocalPlayer

local PartyController = {
	acceptInvite = function(self, p)
		local v = channel:InvokeServer("AcceptInvite", p)

		if not (v.success and v.party) then
			ViewController:notifyError(v.error)
			return false
		end

		self:removeInvite(p)
		ViewController:notify(`You joined {p.DisplayName}'s party.`)
		PartyStore.setParty(v.party)
		return true, v.party
	end,
	createParty = function(_, p)
		local v = channel:InvokeServer("CreateParty", p)

		if not v then
			ViewController:notifyError("Failed to create party.")
			return
		end

		if not (v.success and v.party) then
			ViewController:notifyError(v.error)
			return
		end

		PartyStore.setParty(v.party)

		if p then
			ViewController:notify(`Invited {p.DisplayName} to the party.`)
		else
			ViewController:notify("Created a new party.")
		end

		return v.party
	end,
	declineInvite = function(self, p)
		self:removeInvite(p)
		channel:FireServer("DeclineInvite", p)
	end,
	getParty = function(self, p)
		local parties = self:getParties()

		if parties then
			for _, party in parties do
				if party.players[1] == p then
					return party
				end
			end
		end
	end,
	getParties = function(self)
		local parties = channel:InvokeServer("GetParties")
		PartyStore.setParties(parties)

		return parties
	end,
	invitePlayer = function(_, p)
		local declined = PartyStore.getState().declined

		if declined[p] and tick() - declined[p] < 60 then
			ViewController:notifyError(`You must wait {60 - math.round(tick() - declined[p])} seconds before inviting {p.DisplayName} again.`)

			return nil
		end

		local v = channel:InvokeServer("InvitePlayer", p)

		if v.success and v.party then
			ViewController:notify(`Invited {p.DisplayName} to the party.`)

			return v.party.invited
		end

		ViewController:notifyError(v.error)

		return nil
	end,
	joinParty = function(self, p)
		local v = channel:InvokeServer("JoinParty", p)

		if v.success and v.party then
			PartyStore.setParty(v.party)
			self:removeInvite(p)
			ViewController:notify(`You joined {p.DisplayName}'s party.`)
		else
			ViewController:notifyError(v.error)
		end

		return v.party
	end,
	kickPlayer = function(self, p)
		local v = channel:InvokeServer("KickPlayer", p)

		if v.success and v.party then
			PartyStore.setParty(v.party)

			ViewController:notify(`Kicked {p.DisplayName} from the party.`)
		else
			ViewController:notifyError(v.error)
		end

		self:removeInvited(p)
	end,
	leaveParty = function(_): boolean
		local v = channel:InvokeServer("LeaveParty")

		if not v.success then
			ViewController:notifyError(v.error)
			return false
		end

		PartyStore.setParty(nil)
		ViewController:notify("You left the party.")
		return true
	end,
	updateSetting = function(_, p: string, p2)
		local v = channel:InvokeServer("UpdateSetting", p, p2)

		if v.success and v.party then
			PartyStore.setPartyParams(v.party.partyParams)
		else
			ViewController:notifyError(v.error)
		end
	end,
	removeInvite = function(self, p)
		local invites = PartyStore.getState().invites
		local filtered = tbl.filter(invites, function(p2): boolean
			return p2 ~= p
		end)

		PartyStore.setInvites(filtered)
	end,
	removeInvited = function(self, p)
		local party = PartyStore.getState().party

		if not party then
			return
		end

		local clone = tbl.clone(party)
		local invited = clone.invited
		local v = tbl.find(invited, p)

		if v then
			tbl.remove(invited, v)
			PartyStore.setParty(clone)
		end
	end
}

local function canSendGameInvite(visitorId: number?) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return SocialService:CanSendGameInviteAsync(LocalPlayer, visitorId)
	end)

	return success and result
end

function PartyController.inviteFriend(_, p)
	if not canSendGameInvite(p.VisitorId) then -- inferred equivalent call
		ViewController:notifyError("You cannot send a game invite to this player.")
		return
	end

	local jsonEncode = HttpService:JSONEncode({ senderUserId = LocalPlayer.UserId })

	local experienceInviteOptions = Instance.new("ExperienceInviteOptions")
	experienceInviteOptions.InviteUser = p.VisitorId
	experienceInviteOptions.LaunchData = jsonEncode
	experienceInviteOptions.InviteMessageId = PartyInviteAssetIds["PartyInvite" .. math.random(1, 9)]
	experienceInviteOptions.PromptMessage = `Would you like to invite {p.DisplayName} to your party?`

	ViewController:setView("None")
	SocialService:PromptGameInvite(LocalPlayer, experienceInviteOptions)
	SocialService.GameInvitePromptClosed:Once(function()
		ViewController:setView("Party")
	end)
end

function PartyController.init()
	task.spawn(function()
		while true do
			if canSendGameInvite(nil) then -- inferred equivalent call
				local success, result = pcall(function()
					return LocalPlayer:GetFriendsOnline()
				end)

				if success then
					PartyStore.setFriends(result)
				end

				task.wait(120)
			else
				task.wait(300)
			end
		end
	end)

	local v = channel:InvokeServer("GetCurrentParty")

	if v then
		if v.players[1] then
			ViewController:notify(`You have joined {v.players[1].DisplayName}'s party.`)
		end

		PartyStore.setParty(v)
	end
end

channel:On("DeclineInvite", function(p, p2)
	ViewController:notify(`{p.DisplayName} declined your party invite.`)
	local clone = tbl.clone(PartyStore.getState().declined)
	clone[p] = tick()
	PartyStore.setDeclined(clone)
	PartyStore.setParty(p2)
end)

channel:On("HostChanged", function(p)
	if p == LocalPlayer then
		ViewController:notify("You are now the party leader.")
	else
		ViewController:notify(`{p.DisplayName} is now the party leader.`)
	end
end)

channel:On("Invite", function(p)
	local clone = tbl.clone(PartyStore.getState().invites)
	tbl.insert(clone, p)

	PartyStore.setInvites(clone)
end)

channel:On("Kicked", function(p)
	PartyStore.setParty(nil)
	ViewController:notify(`You were kicked from {p.DisplayName}'s party.`)
end)

channel:On("PlayerJoined", function(p)
	ViewController:notify(`{p.DisplayName} joined the party.`)
end)

channel:On("PlayerKicked", function(p)
	ViewController:notify(`{p.DisplayName} was kicked from the party.`)
end)

channel:On("PlayerLeft", function(p)
	ViewController:notify(`{p.DisplayName} left the party.`)
end)

channel:On("UpdateParty", function(p)
	PartyStore.setParty(p)
end)

channel:On("UpdateParties", function(p)
	PartyStore.setParties(p)
end)

channel:On("RemoveInvite", function(p)
	local clone = tbl.clone(PartyStore.getState().invites)
	local v = tbl.find(clone, p)

	if v then
		tbl.remove(clone, v)
		PartyStore.setInvites(clone)
	end
end)

task.spawn(PartyController.init)
return PartyController