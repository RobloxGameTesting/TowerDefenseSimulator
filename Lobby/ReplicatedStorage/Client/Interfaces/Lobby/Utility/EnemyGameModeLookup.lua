local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EnemyGameModeDisplay = require(script.Parent.EnemyGameModeDisplay)

local content = Content("Gamemodes")

local v = { Special = true }

local v2 = {
	Easy = true,
	Casual = true,
	Intermediate = true,
	Molten = true,
	Fallen = true,
	Frost = true,
	Hardcore = true,
	Voidcore = true,
	PVP = true
}

local v3 = { Halloween2026 = "Solar Requiem" }

local v4 = {}
local v5 = {}
local v6 = {}
local v7 = {}
local v8 = {}
local v9 = {}
local v10 = {}
local v11 = {}
local v12 = {}
local v13 = {}
local v14 = {}
local set = {}
local v15 = {}

local v16 = {}
local valueChangedConnection = nil
local v17 = nil
local v18 = false
local count = 0

local function copyArray(options)
	local result = {}

	for _, v19 in options or {} do
		table.insert(result, v19)
	end

	return result
end

local function insertUnique(list, k: string) -- 6 equivalent calls inferred from this helper
	if not table.find(list, k) then
		table.insert(list, k)
	end
end

local function resetIndexes()
	v4 = {}
	v5 = {}
	v6 = {}
	v7 = {}
	v8 = {}
	v9 = {}
	v10 = {}
	v11 = {}
	v12 = {}
	v13 = {}
	v14 = {}
	set = {}
	v15 = {}
end

local function isGamemodeType(p, p2): boolean -- 6 equivalent calls inferred from this helper
	return p ~= nil and tostring(p) == tostring(p2)
end

local function setModeType(k: string, gamemodeType) -- 1 equivalent call inferred from this helper
	if isGamemodeType(gamemodeType, Enum2.GamemodeType.Evergreen) then -- inferred equivalent call
		v7[k] = Enum2.GamemodeType.Evergreen
	elseif v7[k] == nil then
		v7[k] = gamemodeType
	end
end

local function getEntryData(p: string, p2: string, data)
	if typeof(data) ~= "table" then
		return nil, nil
	end

	if data.Enemies == nil then
		return p2, data
	end

	return v3[p] or data.DisplayName or data.Name or p2, data.Enemies
end

local function canShowLockedEnemies(k: string, p) -- 1 equivalent call inferred from this helper
	if typeof(p) ~= "table" then
		return false
	end

	return isGamemodeType(p.GamemodeType, Enum2.GamemodeType.Evergreen) or v[k] == true -- inferred equivalent call
end

local function isCoreEvergreenMode(k: string, p) -- 1 equivalent call inferred from this helper
	if typeof(p) ~= "table" then
		return false
	end

	return isGamemodeType(p.GamemodeType, Enum2.GamemodeType.Evergreen) and v2[k] == true -- inferred equivalent call
end

local function insertAlwaysVisibleLockedEnemy(p: string) -- 1 equivalent call inferred from this helper
	if set[p] then
		return
	end

	set[p] = true
	table.insert(v14, p)
end

local function formatAppearsInText(name: string)
	if not v18 then
		return ""
	end

	local v19 = v5[name] or {}
	local v20 = v6[name] or {}
	local v21 = v4
	local v22

	if v12[name] and #v12[name] > 0 then
		v19 = v12[name]
		v20 = v13[name] or {}
		v21 = v11
		v22 = "all evergreen modes"
	end

	local count2 = #v21

	if count2 == 0 then
		return ""
	end

	local v23 = {}

	for _, v24 in v21 do
		if not v20[v24] then
			table.insert(v23, v24)
		end
	end

	return EnemyGameModeDisplay.formatAppearsInText(v19, v23, count2, v22)
end

local function rebuildIndexes(result)
	resetIndexes()

	for k, item in result do
		if typeof(item) ~= "table" then
			continue
		end

		for k2, v19 in item do
			local v20

			if typeof(v19) == "table" then
				if v19.Enemies == nil then
					v20 = v19
				else
					k2 = v3[k] or v19.DisplayName or v19.Name or k2

					v20 = v19.Enemies
				end
			else
				k2 = nil
			end

			if not (k2 and typeof(v20) == "table") then
				continue
			end

			insertUnique(v4, k2) -- inferred equivalent call
			setModeType(k2, v19.GamemodeType) -- inferred equivalent call

			local gamemodeType = isGamemodeType(v19.GamemodeType, Enum2.GamemodeType.Evergreen) -- inferred equivalent call
			local coreEvergreenMode = isCoreEvergreenMode(k2, v19) -- inferred equivalent call

			if gamemodeType then
				insertUnique(v8, k2) -- inferred equivalent call
			end

			if coreEvergreenMode then
				insertUnique(v11, k2) -- inferred equivalent call
			end

			for _, v21 in v20 do
				v5[v21] = v5[v21] or {}
				v6[v21] = v6[v21] or {}

				insertUnique(v5[v21], k2) -- inferred equivalent call
				v6[v21][k2] = true

				if gamemodeType then
					v9[v21] = v9[v21] or {}
					v10[v21] = v10[v21] or {}

					insertUnique(v9[v21], k2) -- inferred equivalent call
					v10[v21][k2] = true
				end

				if coreEvergreenMode then
					v12[v21] = v12[v21] or {}
					v13[v21] = v13[v21] or {}

					insertUnique(v12[v21], k2) -- inferred equivalent call
					v13[v21][k2] = true
				end

				if canShowLockedEnemies(k, v19) then -- inferred equivalent call
					insertAlwaysVisibleLockedEnemy(v21) -- inferred equivalent call
				end
			end
		end
	end

	table.sort(v4, EnemyGameModeDisplay.sortModeNames)
	table.sort(v8, EnemyGameModeDisplay.sortModeNames)
	table.sort(v11, EnemyGameModeDisplay.sortModeNames)
	table.sort(v14)

	for _, list in v5 do
		table.sort(list, EnemyGameModeDisplay.sortModeNames)
	end

	for _, list in v9 do
		table.sort(list, EnemyGameModeDisplay.sortModeNames)
	end

	for _, list in v12 do
		table.sort(list, EnemyGameModeDisplay.sortModeNames)
	end
end

local function notify() -- 1 equivalent call inferred from this helper
	count += 1

	for callback in v16 do
		task.defer(callback, count)
	end
end

local function loadMapping(stringValue): boolean
	if not (stringValue and stringValue:IsA("StringValue")) then
		return false
	end

	local value = stringValue.Value

	if v18 and value == v17 then
		return true
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, value)

	if not success or typeof(result) ~= "table" then
		warn(`Failed to decode {stringValue.Name} for lobby enemy gamemode lookup`)
		return false
	end

	v17 = value
	rebuildIndexes(result)
	v18 = true
	notify() -- inferred equivalent call
	return true
end

local function useMappingValue(instance)
	if valueChangedConnection then
		valueChangedConnection:Disconnect()
		valueChangedConnection = nil
	end

	valueChangedConnection = instance:GetPropertyChangedSignal("Value"):Connect(function()
		loadMapping(instance)
	end)

	loadMapping(instance)
end

local lobbyEnemyGameModes = content:FindFirstChild("LobbyEnemyGameModes")

if lobbyEnemyGameModes then
	useMappingValue(lobbyEnemyGameModes)
end

content.ChildAdded:Connect(function(child)
	if child.Name == "LobbyEnemyGameModes" then
		useMappingValue(child)
	end
end)
local EnemyGameModeLookup = {}

function EnemyGameModeLookup.isReady()
	return v18
end

function EnemyGameModeLookup.getVersion()
	return count
end

function EnemyGameModeLookup.subscribe(callback)
	v16[callback] = true

	return function()
		v16[callback] = nil
	end
end

function EnemyGameModeLookup.getModeNames()
	return copyArray(v4)
end

function EnemyGameModeLookup.getEvergreenModeNames()
	return copyArray(v8)
end

function EnemyGameModeLookup.getModes(p: string)
	return copyArray(v5[p])
end

function EnemyGameModeLookup.isEvergreenMode(p: string)
	return isGamemodeType(v7[p], Enum2.GamemodeType.Evergreen) -- inferred equivalent call
end

function EnemyGameModeLookup.isEventMode(p: string)
	return isGamemodeType(v7[p], Enum2.GamemodeType.Event) -- inferred equivalent call
end

function EnemyGameModeLookup.getAlwaysVisibleLockedEnemyNames()
	return copyArray(v14)
end

function EnemyGameModeLookup.getEnemyModesByEnemy()
	local enemyModes = {}

	for k, v19 in v5 do
		enemyModes[k] = copyArray(v19)
	end

	return enemyModes
end

function EnemyGameModeLookup.getAppearsInText(p)
	if p == nil then
		return ""
	end

	local name = p.name
	local v19 = v15[name]

	if v19 then
		return v19
	end

	local v20 = formatAppearsInText(name)
	v15[name] = v20

	return v20
end

return EnemyGameModeLookup