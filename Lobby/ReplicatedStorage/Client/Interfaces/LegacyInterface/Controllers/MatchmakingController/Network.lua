local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LocalPlayer = Players.LocalPlayer

local Network = require(Shared.UI.Network)
local Channel = Network.Channel
local Enum2 = require(Shared.Modules.Enum)

local MatchmakingStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStore)
local MatchmakingStates = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStates)

local ViewController = require(script.Parent.Parent.ViewController)

local channel = Channel("Multiplayer")

local function formatEvent(value) -- 2 equivalent calls inferred from this helper
	return "on" .. value:gsub("%_(%a)", string.upper):gsub("^%a", string.upper)
end

local Network_2 = {}

function Network_2:init()
	if self._setup then
		return
	end

	self._setup = true
	self._mixins = {}

	self._useV2 = nil

	for _, v in ipairs({
		"added",
		"removed",
		"kicked",
		"destroyed",
		"invite_add",
		"invite_remove",
		"update",
		"event"
	}) do
		local v2 = formatEvent(v) -- inferred equivalent call

		if self[v2] then
			self:include(v2, function(...)
				self[v2](self, ...)
			end)

			channel:On(v, function(...)
				self:use(v2, ...)
			end)
		else
			warn(string.format("Network: Missing event handler for %s (%s)", v, v2))
		end
	end

	channel:On("v2:update", function(p)
		MatchmakingStore.setV2Status(p)
	end)

	channel:On("v2:ready", function(p)
		MatchmakingStore.setV2Match(p)
	end)

	channel:On("v2:error", function(p)
		ViewController:notifyError(p)
	end)

	pcall(function()
		self:_getV2()
	end)
end

function Network_2:use(p, ...)
	if not self._setup then
		return
	end

	local mixin = self._mixins[p]

	if mixin then
		mixin(...)
	end
end

function Network_2:include(p, p2)
	if not self._setup then
		return
	end

	self._mixins[p] = p2
end

function Network_2:_getV2()
	self._useV2 = channel:InvokeServer("v2:active") == true
end

function Network_2:isV2(_: boolean?)
	if self._useV2 == nil then
		self:_getV2()
	end

	return self._useV2
end

function Network_2:startMatchmaking(p)
	if self:isV2() then
		return channel:InvokeServer("v2:start", p)
	end

	local party = MatchmakingStore.getParty()
	local singleParty = MatchmakingStore.getSingleParty()

	if not party.leader then
		return false
	end

	local v = channel:InvokeServer(singleParty and "single_start" or "party_start", p)

	if v == Enum2.Result.Success then
		return true
	end

	local v2

	if v and v ~= Enum2.Result.Error then
		v2 = v.result or nil
	end

	return false, v2
end

function Network_2:stopMatchmaking()
	if self:isV2() then
		return channel:InvokeServer("v2:stop")
	end

	local leader = MatchmakingStore.getParty().leader
	local singleParty = MatchmakingStore.getSingleParty()

	if not leader then
		return false
	end

	local selected = channel:InvokeServer(singleParty and "single_stop" or "party_stop") == Enum2.Result.Success

	if selected then
		MatchmakingStore.stopSearch()
	end

	return selected
end

function Network_2.customEvent(_, p, ...)
	return (channel:FireServer("party_event", {
		type = p,
		data = { ... }
	}))
end

function Network_2.customInvoke(_, p, ...)
	return channel:InvokeServer("party_invoke", {
		type = p,
		data = { ... }
	})
end

function Network_2.createParty(_, single): boolean
	local v = channel:InvokeServer(single and "single_create" or "party_create")

	if not v or v == Enum2.Result.Error then
		return false
	end

	MatchmakingStore.setMatchState(MatchmakingStates.IDLE)
	MatchmakingStore.setParty({
		id = v.id,
		single = single,
		state = v.state,
		children = {
			[LocalPlayer.UserId] = { player = LocalPlayer, session = {} }
		}
	})

	return true
end

function Network_2.kickPlayer(_, p): boolean
	return channel:InvokeServer("party_kick", p) ~= Enum2.Result.Error
end

function Network_2.leaveParty(_)
	local selected = channel:InvokeServer("party_leave") == Enum2.Result.Success

	if selected then
		MatchmakingStore.resetParty()
	end

	return selected
end

function Network_2.invitePlayer(_, p): boolean
	return channel:InvokeServer("invite_player", p) == Enum2.Result.Success
end

function Network_2.inviteAction(_, id, p)
	local v = channel:InvokeServer("invite_action", id, p)

	if v == Enum2.Result.Error or not v then
		return false, v
	end

	if v == Enum2.Result.Success then
		return true
	end

	local child = v.children[tostring(v.state.group_leader)]

	if child then
		ViewController:notify(string.format("You have joined %s's party!", child.player.Name))
	end

	MatchmakingStore.setParty({ id = id, single = false, state = v.state, children = v.children })

	return true
end

function Network_2.onKicked(_)
	MatchmakingStore.resetParty()
end

function Network_2.onRemoved(_, p)
	MatchmakingStore.removeMembers(p)
end

function Network_2.onAdded(_, p)
	MatchmakingStore.addMembers(p)
end

function Network_2.onDestroyed(_)
	MatchmakingStore.resetParty()
end

function Network_2.onUpdate(_, p)
	MatchmakingStore.setState({ state = p.state, children = p.children })
end

function Network_2:onEvent(p)
	local event = p.event
	local data = p.data

	if not event then
		return
	end

	self:use(formatEvent(event), data) -- inferred equivalent call
end

function Network_2.onInviteAdd(_, p)
	MatchmakingStore.addInvite({ id = p.id, player = p.creator })
end

function Network_2.onInviteRemove(_, p)
	MatchmakingStore.removeInvite(p)
end

return Network_2