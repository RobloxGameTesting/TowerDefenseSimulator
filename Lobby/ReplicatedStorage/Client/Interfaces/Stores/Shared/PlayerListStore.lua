local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	Username = "",
	DisplayName = "",
	Team = Enum2.Team.Player,
	Status = nil,
	Tag = nil,
	Blocked = false,
	Friended = false,
	Requested = false,
	Verified = false,
	VIP = false,
	UserId = 0,
	Map = "Grass Isle",
	Cash = 0,
	MapsCleared = 0,
	LoginStreak = 0,
	PVPWins = 0,
	PVPLosses = 0,
	EnemiesSent = 0,
	EnemiesKilled = 0,
	Rank = -1,
	Towers = { "Accelerator", "Accelerator", "Accelerator", "Accelerator" },
	Medals = { Easy = 0, Normal = 0, Insane = 0 },
	Stats = { Cash = 0, Triumphs = 0, Deaths = 0, Level = 0 }
}

local v2 = {
	players = {},
	selected = nil,
	showProfile = false,
	visible = true,
	contentSize = Vector2.zero,
	absolutePosition = Vector2.zero,
	absoluteSize = Vector2.zero
}

local signal, v3 = Charm.signal(v2)

local PlayerListStore = {}
PlayerListStore.getState = signal

local function sortPlayers(p)
	tbl.sort(p, function(p2, p3): boolean
		if p2.Stats.Level == p3.Stats.Level then
			return p2.DisplayName < p3.DisplayName
		end

		return p2.Stats.Level > p3.Stats.Level
	end)
end

local function setStateKey(p: string, p2) -- 6 equivalent calls inferred from this helper
	local v4 = signal()

	if v4[p] == p2 then
		return
	end

	local clone = tbl.clone(v4)
	clone[p] = p2
	v3(clone)
end

function PlayerListStore.showProfile(flag: boolean)
	setStateKey("showProfile", flag) -- inferred equivalent call
end

function PlayerListStore.selectProfile(selected: number?)
	local v4 = signal()

	if v4.selected == selected and v4.showProfile == (selected ~= nil) then
		return
	end

	local clone = tbl.clone(v4)
	clone.selected = selected
	clone.showProfile = selected ~= nil
	v3(clone)
end

function PlayerListStore.selectUser(p: number?)
	setStateKey("selected", p) -- inferred equivalent call
end

function PlayerListStore.update(p)
	local v4 = signal()

	local clone = tbl.deepClone(v4.players)
	local v5 = false

	for k, v6 in clone do
		if v6.UserId == p.UserId then
			clone[k] = tbl.deepClone(p)
			v5 = true
			break
		end
	end

	if not v5 and Players:GetPlayerByUserId(p.UserId) then
		tbl.insert(clone, tbl.deepClone(tbl.merge({}, v, p)))
		v5 = true
	end

	if not v5 then
		return
	end

	tbl.sort(clone, function(p2, p3): boolean
		if p2.Stats.Level == p3.Stats.Level then
			return p2.DisplayName < p3.DisplayName
		end

		return p2.Stats.Level > p3.Stats.Level
	end)

	local clone2 = tbl.clone(v4)
	clone2.players = clone
	v3(clone2)
end

function PlayerListStore.remove(p: number)
	local v4 = signal()
	local clone = tbl.deepClone(v4.players)
	local v5 = false

	for k, v6 in clone do
		if v6.UserId == p then
			tbl.remove(clone, k)
			v5 = true
			break
		end
	end

	if not v5 then
		return
	end

	local clone2 = tbl.clone(v4)
	clone2.players = clone
	v3(clone2)
end

function PlayerListStore.setPlayers(p)
	local clone = tbl.deepClone(p)
	tbl.sort(clone, function(p2, p3): boolean
		if p2.Stats.Level == p3.Stats.Level then
			return p2.DisplayName < p3.DisplayName
		end

		return p2.Stats.Level > p3.Stats.Level
	end)

	local clone2 = tbl.clone(signal())
	clone2.players = clone
	v3(clone2)
end

function PlayerListStore.setPlayerlistVisible(flag: boolean)
	setStateKey("visible", flag) -- inferred equivalent call
end

function PlayerListStore.setPlayerListContentSize(vector2: Vector2)
	setStateKey("contentSize", vector2) -- inferred equivalent call
end

function PlayerListStore.setPlayerListAbsolutePosition(vector2: Vector2)
	setStateKey("absolutePosition", vector2) -- inferred equivalent call
end

function PlayerListStore.setPlayerListAbsoluteSize(vector2: Vector2)
	setStateKey("absoluteSize", vector2) -- inferred equivalent call
end

return PlayerListStore