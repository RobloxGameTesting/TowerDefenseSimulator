local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	visible = false,
	mapOverrideVisible = false,
	readyPlayers = 0,
	totalPlayers = 0,
	vetoPlayers = 0,
	totalVetoPlayers = 0,
	voteTimeLeft = 0,
	isReady = false,
	gameGuiHotbarPosition = UDim2.new(0.5, 0, 1, -16)
}

local signal, v2 = Charm.signal(v)

local IntermissionStore = {
	OverrideMap = Signal.new(),
	LoadInventory = Signal.new(),
	Ready = Signal.new(),
	Veto = Signal.new()
}

IntermissionStore.getState = signal

local function setField(p: string, p2) -- 9 equivalent calls inferred from this helper
	local v3 = signal()

	if v3[p] == p2 then
		return
	end

	local clone = tbl.clone(v3)
	clone[p] = p2
	v2(clone)
end

function IntermissionStore.setIntermissionVisible(flag: boolean)
	setField("visible", flag) -- inferred equivalent call
end

function IntermissionStore.setMapOverrideVisible(flag: boolean)
	setField("mapOverrideVisible", flag) -- inferred equivalent call
end

function IntermissionStore.setReadyPlayers(p: number)
	setField("readyPlayers", p) -- inferred equivalent call
end

function IntermissionStore.setTotalPlayers(p: number)
	setField("totalPlayers", p) -- inferred equivalent call
end

function IntermissionStore.setVetoPlayers(p: number)
	setField("vetoPlayers", p) -- inferred equivalent call
end

function IntermissionStore.setTotalVetoPlayers(p: number)
	setField("totalVetoPlayers", p) -- inferred equivalent call
end

function IntermissionStore.setVoteTimeLeft(p: number)
	setField("voteTimeLeft", p) -- inferred equivalent call
end

function IntermissionStore.setGameGuiHotbarPosition(udim: UDim2)
	setField("gameGuiHotbarPosition", udim) -- inferred equivalent call
end

function IntermissionStore.setIsReady(flag: boolean)
	setField("isReady", flag) -- inferred equivalent call
end

return IntermissionStore