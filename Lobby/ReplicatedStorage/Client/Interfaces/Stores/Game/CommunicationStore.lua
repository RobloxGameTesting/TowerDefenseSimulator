local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Communication = require(ReplicatedStorage.Shared.Data.Communication)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({
	open = false,
	openAtMouse = false,
	suggestions = {},
	cooldowns = {},
	dismissed = {},
	focusedSuggestion = nil
})

local CommunicationStore = {}
CommunicationStore.getState = signal

local function removeSuggestionFromState(state, p: string) -- 3 equivalent calls inferred from this helper
	state.suggestions[p] = nil
	state.dismissed[p] = nil

	if state.focusedSuggestion == p then
		state.focusedSuggestion = nil
	end
end

local function removeMatchingTowerPingSuggestions(state, p)
	local suggestionTowerPingKey = Communication.getSuggestionTowerPingKey(p)

	if not suggestionTowerPingKey then
		return
	end

	for k, suggestion in state.suggestions do
		if k ~= p.id and Communication.getSuggestionTowerPingKey(suggestion) == suggestionTowerPingKey then
			removeSuggestionFromState(state, k) -- inferred equivalent call
		end
	end
end

local function addSuggestionToState(clone, p) -- 2 equivalent calls inferred from this helper
	removeMatchingTowerPingSuggestions(clone, p)
	clone.suggestions[p.id] = p
	clone.dismissed[p.id] = nil
end

function CommunicationStore.setOpen(flag: boolean, flag2: boolean?)
	local clone = tbl.deepClone(signal())
	clone.open = flag == true
	clone.openAtMouse = clone.open and flag2 == true
	v(clone)
end

function CommunicationStore.toggle(flag: boolean?)
	local clone = tbl.deepClone(signal())
	clone.open = not clone.open
	clone.openAtMouse = clone.open and flag == true
	v(clone)
end

function CommunicationStore.addSuggestion(p)
	local clone = tbl.deepClone(signal())
	addSuggestionToState(clone, p) -- inferred equivalent call
	v(clone)
end

function CommunicationStore.setSuggestions(options)
	local clone = tbl.deepClone(signal())
	clone.suggestions = {}

	local v2 = {}

	for _, v3 in options or {} do
		tbl.insert(v2, v3)
	end

	tbl.sort(v2, function(p, p2): boolean
		local v3 = typeof(p.createdAt) ~= "number" and 0 or p.createdAt
		local v4 = typeof(p2.createdAt) ~= "number" and 0 or p2.createdAt

		if v3 == v4 then
			return p.id < p2.id
		end

		return v3 < v4
	end)

	for _, v3 in v2 do
		addSuggestionToState(clone, v3) -- inferred equivalent call
	end

	v(clone)
end

function CommunicationStore.removeSuggestion(p: string)
	local clone = tbl.deepClone(signal())
	removeSuggestionFromState(clone, p) -- inferred equivalent call
	v(clone)
end

function CommunicationStore.removeSuggestions(callback)
	local v2 = signal()
	local v3 = {}

	for k, suggestion in v2.suggestions do
		if callback(suggestion) then
			tbl.insert(v3, k)
		end
	end

	if #v3 == 0 then
		return
	end

	local clone = tbl.deepClone(v2)

	for _, v4 in v3 do
		removeSuggestionFromState(clone, v4) -- inferred equivalent call
	end

	v(clone)
end

function CommunicationStore.updateCooldown(p: string, p2: number?)
	local clone = tbl.deepClone(signal())
	clone.cooldowns[p] = p2
	v(clone)
end

function CommunicationStore.dismissNotification(p: string)
	local clone = tbl.deepClone(signal())
	clone.dismissed[p] = true
	v(clone)
end

function CommunicationStore.focusSuggestion(focusedSuggestion: string)
	local clone = tbl.deepClone(signal())
	clone.focusedSuggestion = focusedSuggestion
	v(clone)
end

return CommunicationStore