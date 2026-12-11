local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local MatchmakingStates = require(script.Parent.MatchmakingStates)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local LocalPlayer = Players.LocalPlayer

local function shouldPopulate(p) -- 2 equivalent calls inferred from this helper
	if RunService:IsRunning() then
		return {}
	end

	return p
end

local v = {
	active = false,
	challenge = nil,
	christmas = nil,
	count = 0,
	currentState = {},
	difficulty = nil,
	id = nil,
	invites = shouldPopulate({ [HttpService:GenerateGUID(false)] = LocalPlayer }), -- inferred equivalent call
	kickingPlayers = {},
	matchState = MatchmakingStates.IDLE,
	mode = "",
	night = nil,
	noCancel = false,
	party = shouldPopulate({ leader = nil, lookup = {}, players = {} }), -- inferred equivalent call
	search = { started = 0, result = {} },
	single = false,
	v2status = nil
}

local signal, v2 = Charm.signal(v)
local signal2, setDirectStatue = Charm.signal(nil)

local function cloneArray(options) -- 4 equivalent calls inferred from this helper
	local array = {}

	for k, v3 in options or {} do
		array[k] = v3
	end

	return array
end

local function cloneMap(state) -- 1 equivalent call inferred from this helper
	local map = {}

	for k, v3 in state or {} do
		map[k] = v3
	end

	return map
end

local function cloneParty(data)
	local leader

	if data then
		leader = data.leader or nil
	end

	local party = { leader = leader, lookup = 0, players = 0 }
	local lookup

	if data then
		lookup = {}

		for k, v3 in data.lookup or {} do
			lookup[k] = v3
		end

		if not lookup then
			lookup = nil
		end
	end

	party.lookup = lookup
	local v3

	if data then
		v3 = data.players
	end

	party.players = cloneArray(v3) -- inferred equivalent call
	return party
end

local function cloneSearch(p) -- 3 equivalent calls inferred from this helper
	local search = {
		started = p and p.started or 0,
		result = 0
	}
	local v3

	if p then
		v3 = p.result
	end

	search.result = cloneArray(v3) -- inferred equivalent call
	return search
end

local function cloneSelection(data) -- 1 equivalent call inferred from this helper
	return {
		challenge = data.challenge,
		christmas = data.christmas,
		difficulty = data.difficulty,
		mode = data.mode or "",
		night = data.night
	}
end

local function cloneState(data)
	local state = {
		active = data.active,
		challenge = data.challenge,
		christmas = data.christmas,
		count = data.count,
		currentState = 0,
		difficulty = 0,
		id = 0,
		invites = 0,
		kickingPlayers = 0,
		matchState = 0,
		mode = 0,
		night = 0,
		noCancel = 0,
		party = 0,
		search = 0,
		single = 0,
		v2status = 0
	}
	local currentState = {}

	for k, v3 in data.currentState or {} do
		currentState[k] = v3
	end

	state.currentState = currentState
	state.difficulty = data.difficulty
	state.id = data.id
	local invites = {}

	for k, v3 in data.invites or {} do
		invites[k] = v3
	end

	state.invites = invites
	local kickingPlayers = {}

	for k, v3 in data.kickingPlayers or {} do
		kickingPlayers[k] = v3
	end

	state.kickingPlayers = kickingPlayers
	state.matchState = data.matchState
	state.mode = data.mode
	state.night = data.night
	state.noCancel = data.noCancel
	state.party = cloneParty(data.party)
	state.search = cloneSearch(data.search) -- inferred equivalent call
	state.single = data.single
	state.v2status = data.v2status
	return state
end

local function setFields(items, options)
	local state = cloneState(signal())

	for k, item in items do
		state[k] = item
	end

	for _, v3 in options or {} do
		state[v3] = nil
	end

	v2(state)
end

local function getPlayerFromChild(player) -- 1 equivalent call inferred from this helper
	if typeof(player) == "Instance" and player:IsA("Player") then
		return player
	end

	return if type(player) == "table" then player.player else nil
end

local function parseParty(state, children)
	local group_leader = state and state.group_leader
	local players = {}
	local leader = nil

	for _, v3 in children or {} do
		v3 = getPlayerFromChild(v3) -- inferred equivalent call

		if not v3 then
			continue
		end

		if v3.UserId == group_leader then
			table.insert(players, 1, v3)
			leader = v3
		else
			table.insert(players, v3)
		end
	end

	return { leader = leader, players = players }
end

local function getNumberField(session, items) -- 2 equivalent calls inferred from this helper
	for _, item in items do
		local v3 = session and session[item]

		if v3 ~= nil then
			return tonumber(v3) or 0
		end
	end

	return 0
end

local function parseSearch(search, state)
	local search2 = cloneSearch(search) -- inferred equivalent call

	if not (state and state.player_array) then
		return search2
	end

	local v3 = {}

	for _, v4 in state.player_array do
		local session = v4.session or {}

		local v5 = {
			Name = v4.name,
			UserId = v4.userId,
			Session = {
				Level = session.level,
				Towers = session.towers or {},
				Triumphs = getNumberField(session, { "wins", "triumphs" }), -- inferred equivalent call
				Losses = getNumberField(session, { "losses", "loses" }) -- inferred equivalent call
			}
		}
		table.insert(v3, v5)
	end

	search2.result = v3

	return search2
end

local MatchmakingStore = {}
MatchmakingStore.getState = signal
MatchmakingStore.getDirectStatue = signal2
MatchmakingStore.setDirectStatue = setDirectStatue

function MatchmakingStore.getActive()
	return signal().active
end

function MatchmakingStore.getCount()
	return signal().count
end

function MatchmakingStore.getCurrentState()
	return signal().currentState
end

function MatchmakingStore.getInvites()
	return signal().invites
end

function MatchmakingStore.getKickingPlayers()
	return signal().kickingPlayers
end

function MatchmakingStore.getMatchState()
	return signal().matchState
end

function MatchmakingStore.getNoCancel()
	return signal().noCancel
end

function MatchmakingStore.getParty()
	return signal().party
end

function MatchmakingStore.getSearch()
	return signal().search
end

function MatchmakingStore.getSelection()
	return cloneSelection(signal()) -- inferred equivalent call
end

function MatchmakingStore.getSingleParty(): boolean
	return signal().single == true
end

function MatchmakingStore.getV2Status()
	return signal().v2status
end

function MatchmakingStore.getCanCancel()
	local v3 = signal()
	local canCancel

	if v3.party.leader == LocalPlayer then
		canCancel = not v3.noCancel
	else
		canCancel = false
	end

	return canCancel
end

function MatchmakingStore.getCanStartMatchmaking()
	local v3 = signal()
	local party = v3.party
	local canStartMatchmaking

	if v3.matchState < MatchmakingStates.SEARCHING then
		canStartMatchmaking = not party.leader or party.leader == LocalPlayer
	else
		canStartMatchmaking = false
	end

	return canStartMatchmaking
end

function MatchmakingStore.getIsInParty(): boolean
	return #signal().party.players > 0
end

function MatchmakingStore.setActive(active: boolean)
	setFields({ active = active })
end

function MatchmakingStore.setCount(count: number)
	setFields({ count = count })
end

function MatchmakingStore.setKickingPlayers(options)
	setFields({ kickingPlayers = cloneArray(options) }) -- inferred equivalent call
end

function MatchmakingStore.updateSelectionState(p)
	local v3 = {
		matchState = p.matchState,
		mode = p.mode or ""
	}

	local v4 = {}

	for _, v5 in { "night", "christmas", "difficulty", "challenge" } do
		if p[v5] == nil then
			table.insert(v4, v5)
		else
			v3[v5] = p[v5]
		end
	end

	setFields(v3, v4)
end

function MatchmakingStore.addInvite(p)
	local v3 = signal()

	if v3.invites[p.id] then
		return
	end

	local invites = {}

	for k, v4 in v3.invites or {} do
		invites[k] = v4
	end

	invites[p.id] = p.player

	setFields({ invites = invites })
end

function MatchmakingStore.removeInvite(p: string)
	local invites = {}

	for k, v3 in signal().invites or {} do
		invites[k] = v3
	end

	invites[p] = nil

	setFields({ invites = invites })
end

function MatchmakingStore.setParty(data)
	local v3 = signal()
	local currentState = {}

	local v4 = {
		currentState = 0,
		single = 0,
		id = 0,
		party = 0,
		search = 0
	}

	for k, v5 in data.state or {} do
		currentState[k] = v5
	end

	v4.currentState = currentState
	v4.single = data.single
	v4.id = data.id
	v4.party = parseParty(data.state, data.children)
	v4.search = parseSearch(v3.search, data.state)
	setFields(v4)
end

function MatchmakingStore.resetParty()
	setFields({
		single = false,
		matchState = MatchmakingStates.IDLE,
		currentState = {},
		party = { leader = nil, players = {} },
		search = { started = 0, result = {} }
	}, { "id" })
end

function MatchmakingStore.setState(p)
	local v3 = signal()

	if v3.id == nil then
		return
	end

	local state = p.state
	local children = p.children or v3.party.players or {}
	local search = parseSearch(v3.search, state)
	local matchState = v3.matchState

	if state.is_active then
		if state.is_teleporting then
			matchState = MatchmakingStates.MATCHED
		elseif state.is_searching then
			if matchState ~= MatchmakingStates.SEARCHING then
				matchState = MatchmakingStates.SEARCHING
				search.started = os.time()
			end
		else
			matchState = MatchmakingStates.IDLE
		end
	else
		matchState = MatchmakingStates.IDLE
	end

	setFields({
		currentState = cloneMap(state), -- inferred equivalent call
		party = parseParty(state, children),
		search = search,
		matchState = matchState
	})
end

function MatchmakingStore.setMatchState(matchState: number)
	setFields({ matchState = matchState })
end

function MatchmakingStore.setMembers(p)
	setFields({ party = cloneParty(p) })
end

function MatchmakingStore.addMembers(items)
	local players = {}

	for k, v3 in signal().party.players or {} do
		players[k] = v3
	end

	for _, item in items do
		if table.find(players, item) then
			continue
		end

		if item ~= LocalPlayer then
			ViewController:notify(string.format("%s has joined the party", item.Name))
		end

		table.insert(players, item)
	end

	setFields({
		party = { leader = signal().party.leader, players = players }
	})
end

function MatchmakingStore.removeMembers(items)
	local players = {}

	for k, v3 in signal().party.players or {} do
		players[k] = v3
	end

	for _, item in items do
		local index = table.find(players, item)

		if not (index and index > 0) then
			continue
		end

		if item ~= LocalPlayer then
			ViewController:notify(string.format("%s has left the party", item.Name))
		end

		table.remove(players, index)
	end

	setFields({
		party = { leader = signal().party.leader, players = players }
	})
end

function MatchmakingStore.startSearch()
	if signal().matchState == MatchmakingStates.SEARCHING then
		return
	end

	local v3 = { matchState = MatchmakingStates.SEARCHING, search = 0 }
	local search = { started = os.time(), result = 0 }
	local v4 = {}

	for k, v5 in signal().search.result or {} do
		v4[k] = v5
	end

	search.result = v4
	v3.search = search
	setFields(v3)
end

function MatchmakingStore.stopSearch()
	setFields({ matchState = MatchmakingStates.IDLE })
end

function MatchmakingStore.searchResult(options)
	setFields({
		matchState = MatchmakingStates.MATCHED,
		search = { started = signal().search.started, result = cloneArray(options) } -- inferred equivalent call
	})
end

function MatchmakingStore.setV2Match(p)
	local v3 = {}

	for _, ticket in p.tickets do
		for _, player in ticket.players do
			local data = player.data or {}
			local userId = player.userId or -1

			if player.player then
				userId = player.player.UserId
			end

			local success, nameFromUserIdAsync = pcall(Players.GetNameFromUserIdAsync, Players, userId)

			table.insert(v3, {
				Name = not success and "?" or nameFromUserIdAsync,
				UserId = userId,
				Session = {
					Level = player.level,
					Towers = data.towers or {},
					Triumphs = tonumber(data.triumphs) or 0,
					Losses = tonumber(data.losses) or 0
				}
			})
		end
	end

	setFields({
		search = { started = signal().search.started, result = v3 },
		matchState = MatchmakingStates.MATCHED,
		v2status = "ready"
	})
end

function MatchmakingStore.setV2Status(v2status: string?)
	local v3 = signal()
	local search = cloneSearch(v3.search) -- inferred equivalent call
	local matchState = v3.matchState
	local v4 = v2status == nil and { "v2status" } or nil

	if v2status == nil then
		matchState = MatchmakingStates.IDLE
	elseif v2status == "pending" or v2status == "matching" then
		if matchState == MatchmakingStates.IDLE then
			search.started = os.time()
		end

		matchState = MatchmakingStates.SEARCHING
	end

	setFields({
		noCancel = v2status == "confirming" or v2status == "canceling",
		v2status = v2status,
		matchState = matchState,
		search = search
	}, v4)
end

return MatchmakingStore