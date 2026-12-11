local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Content = require(script.Parent.Content)
local PVPRanks = require(script.PVPRanks)
local PVPSeasons = require(script.PVPSeasons)

local pvp = Content("Gamemodes"):WaitForChild("PVP")

local isServer = RunService:IsServer()

local gamemodeWaves = isServer and ServerStorage:FindFirstChild("GamemodeWaves") or nil

local function getPVPDifficulty(value: string?) -- 2 equivalent calls inferred from this helper
	local v = value or "PVP_lowRanks"
	local child = pvp.Difficulties:FindFirstChild(v)
	assert(child, `Difficulty not found: {v}`)
	return child
end

local function getWaveData(value: string?)
	local pvpDifficulty = getPVPDifficulty(value) -- inferred equivalent call
	local waves = pvpDifficulty:FindFirstChild("Waves")

	if not waves and isServer and gamemodeWaves then
		local pvp2 = gamemodeWaves:FindFirstChild("PVP")
		local child = pvp2 and pvp2:FindFirstChild(pvpDifficulty.Name)
		waves = child and child:FindFirstChild("Waves")
	end

	if waves then
		return require(waves)
	end

	return { ExtraOptions = {} }
end

local PVPConstants = {}
PVPConstants.getPVPWaveData = getWaveData

function PVPConstants.getSpawnableEnemies(value: string)
	local spawnableEnemies = getPVPDifficulty(value):FindFirstChild("SpawnableEnemies") -- inferred equivalent call

	assert(spawnableEnemies, `SpawnableEnemies not found in {value}`)
	return require(spawnableEnemies)
end

function PVPConstants.getWaveTime(p: string?)
	return getWaveData(p).ExtraOptions.WaveTime or 40
end

function PVPConstants.getLoadoutSize(p: string?)
	return getWaveData(p).ExtraOptions.LoadoutSize or 4
end

function PVPConstants.getConsumableLoadoutSize(p: string?)
	return getWaveData(p).ExtraOptions.ConsumableLoadoutSize or 4
end

function PVPConstants.getActiveSeason()
	local serverTimeNow = workspace:GetServerTimeNow()

	for _, pvpSeason in pairs(PVPSeasons) do
		if
			pvpSeason.startsAt
			and pvpSeason.endsAt
			and pvpSeason.startsAt.UnixTimestamp <= serverTimeNow
			and serverTimeNow <= pvpSeason.endsAt.UnixTimestamp
		then
			return pvpSeason
		end
	end

	return nil
end

function PVPConstants.getLastSeason()
	local pvpSeasons = {}

	for _, pvpSeason in PVPSeasons do
		table.insert(pvpSeasons, pvpSeason)
	end

	table.sort(pvpSeasons, function(a, b): boolean
		return a.endsAt.UnixTimestamp < b.endsAt.UnixTimestamp
	end)

	return pvpSeasons[#pvpSeasons]
end

PVPConstants.RANK_DATA = PVPRanks
PVPConstants.SEASON_DATA = PVPSeasons
PVPConstants.RANK_DIFFICULTIES = {
	["PVP_lowRanks"] = NumberRange.new(0, 499),
	PVP_midRanks = NumberRange.new(500, 1799),
	PVP_highRanks = NumberRange.new(1800, 1e999)
}

PVPConstants.ARENA_IMAGES = {
	PVP_lowRanks = "rbxassetid://96068039844843",
	PVP_midRanks = "rbxassetid://111007445869339",
	PVP_highRanks = "rbxassetid://88240765692605"
}

PVPConstants.ARENA_NAMES = {
	PVP_lowRanks = "Basic Arena",
	PVP_midRanks = "Molten Arena",
	PVP_highRanks = "Fallen Arena"
}
PVPConstants.RATING_PERIOD_LENGTH = 4
PVPConstants.MATCHES_UNTIL_RANKED = 0
return PVPConstants