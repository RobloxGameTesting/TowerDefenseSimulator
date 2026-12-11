local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Charm = require(ReplicatedStorage.Packages.Charm)

local function shouldPopulate(p: number, p2: number)
	return if RunService:IsRunning() then p2 else p
end
local v = {
	coins = RunService:IsRunning() and 0 or 9000000000,
	experience = 0,
	gems = 0,
	level = 0,
	loses = 0,
	revivetickets = 0,
	spintickets = 0,
	timescaletickets = 0,
	triumphs = 0,
	tutorial = 1,
	wins = 0
}
RunService:IsRunning()

v.gems = 0
RunService:IsRunning()

v.level = 0
local v2 = math.random(20, 1000)
v.loses = RunService:IsRunning() and 0 or v2
v.revivetickets = RunService:IsRunning() and 0 or 100
v.spintickets = RunService:IsRunning() and 0 or 100
v.timescaletickets = RunService:IsRunning() and 0 or 100
local v3 = math.random(20, 1000)
v.triumphs = RunService:IsRunning() and 0 or v3

local v4 = math.random(20, 1000)
v.wins = RunService:IsRunning() and 0 or v4

local v5 = {
	Coins = "coins",
	Experience = "experience",
	Gems = "gems",
	Level = "level",
	Loses = "loses",
	ReviveTickets = "revivetickets",
	SpinTickets = "spintickets",
	TimescaleTickets = "timescaletickets",
	Triumphs = "triumphs",
	Tutorial = "tutorial",
	Wins = "wins"
}

local signal, v6 = Charm.signal(v)

local function setKey(p: string, p2: number) -- 2 equivalent calls inferred from this helper
	local v7 = signal()

	if v7[p] == p2 then
		return
	end

	local clone = table.clone(v7)
	clone[p] = p2
	v6(clone)
end

local PlayerStatsStore = {}
PlayerStatsStore.getState = signal

function PlayerStatsStore.getCoins()
	return signal().coins
end

function PlayerStatsStore.getExperience()
	return signal().experience
end

function PlayerStatsStore.getGems()
	return signal().gems
end

function PlayerStatsStore.getLevel()
	return signal().level
end

function PlayerStatsStore.getReviveTickets()
	return signal().revivetickets
end

function PlayerStatsStore.getSpinTickets()
	return signal().spintickets
end

function PlayerStatsStore.getTimescaleTickets()
	return signal().timescaletickets
end

function PlayerStatsStore.getShowGems(): boolean
	local v7 = signal()
	return (v7.level or 0) >= 50 or (v7.gems or 0) > 0
end

function PlayerStatsStore.setTutorial(p: number)
	setKey("tutorial", p) -- inferred equivalent call
end

function PlayerStatsStore.setValue(p: string, p2: number)
	local v7 = v5[p]

	if not v7 then
		return
	end

	setKey(v7, p2) -- inferred equivalent call
end

return PlayerStatsStore