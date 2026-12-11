local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({
	declined = {},
	invites = {},
	party = nil,
	parties = {},
	friends = {}
})
local PartyStore = {}
PartyStore.getState = signal

function PartyStore.setDeclined(declined)
	local v2 = signal()

	if v2.declined == declined then
		return
	end

	local clone = tbl.clone(v2)
	clone.declined = declined
	v(clone)
end

function PartyStore.setInvites(invites)
	local v2 = signal()

	if v2.invites == invites then
		return
	end

	local clone = tbl.clone(v2)
	clone.invites = invites
	v(clone)
end

function PartyStore.setParty(party)
	local v2 = signal()

	if v2.party == party then
		return
	end

	local clone = tbl.clone(v2)
	clone.party = party
	v(clone)
end

function PartyStore.setParties(parties)
	local v2 = signal()

	if v2.parties == parties then
		return
	end

	local clone = tbl.clone(v2)
	clone.parties = parties
	v(clone)
end

function PartyStore.setPartyParams(partyParams)
	local v2 = signal()

	if not v2.party or v2.party.partyParams == partyParams then
		return
	end

	local clone = tbl.clone(v2.party)
	clone.partyParams = partyParams

	local clone2 = tbl.clone(v2)
	clone2.party = clone
	v(clone2)
end

function PartyStore.setFriends(friends)
	local v2 = signal()

	if v2.friends == friends then
		return
	end

	local clone = tbl.clone(v2)
	clone.friends = friends
	v(clone)
end

return PartyStore