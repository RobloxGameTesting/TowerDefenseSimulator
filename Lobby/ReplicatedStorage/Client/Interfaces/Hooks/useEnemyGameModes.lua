local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces

local EnemyGameModeDisplay = require(Interfaces.Lobby.Utility.EnemyGameModeDisplay)
local EnemyGameModeLookup = require(Interfaces.Lobby.Utility.EnemyGameModeLookup)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local function formatManualGameModes(gameModes)
	local set = {}
	local v = {}

	for _, v2 in ipairs(gameModes or {}) do
		if typeof(v2) ~= "string" or set[v2] then
			continue
		end

		set[v2] = true
		table.insert(v, v2)
	end

	table.sort(v, EnemyGameModeDisplay.sortModeNames)

	if #v == 0 then
		return EnemyGameModeDisplay.formatAppearsInText({}, {}, 0)
	end

	local v2 = {}

	for _, v3 in v do
		table.insert(v2, EnemyGameModeDisplay.getRichText(v3))
	end

	return `Appears in: {table.concat(v2, ", ")}`
end

local function useEnemyGameModes(p)
	local state, setState = useState(EnemyGameModeLookup.getVersion())

	useEffect(function()
		return EnemyGameModeLookup.subscribe(function(p2)
			setState(p2)
		end)
	end, {})

	return useMemo(function()
		if p == nil or typeof(p) ~= "table" or p.gameModes == nil then
			return EnemyGameModeLookup.getAppearsInText(p)
		end

		return formatManualGameModes(p.gameModes)
	end, { p, state })
end

return useEnemyGameModes