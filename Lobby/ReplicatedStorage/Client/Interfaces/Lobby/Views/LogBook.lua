local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Hooks = Interfaces.Hooks
local Components = Interfaces.Lobby.Components

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EnemyGameModeLookup = require(Interfaces.Lobby.Utility.EnemyGameModeLookup)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useAchievements = require(ReplicatedStorage.Client.Interfaces.Hooks.useAchievements)

local LogBook = require(Components.LogBook)

local getEnemyIcon = require(Hooks.getEnemyIcon)
local useCache = require(Hooks.useCache)
local useFFlag = require(Hooks.useFFlag)
local useSandboxUnlock = require(Hooks.useSandboxUnlock)
local useSound = require(Hooks.useSound)
local useViewEnabled = require(Hooks.useViewEnabled)

local createElement = React.createElement
local useState = React.useState
local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo

local content = Content("NewEnemies")
local content2 = Content("Maps")
local channel = Network.Channel("Inventory")
local channel2 = NewNetwork.Channel("Achievements")

local v = {}
local v2 = {}

local v3 = { "Survival", "Hardcore" }

local v4 = { Warden = true, ["Spooky Tank"] = true, Shadow = true, Tank = true }

local v5 = {
	Easy = { Color = Color3.fromRGB(29, 177, 95), Image = 112696659470062, MaxWaves = 25 },
	Casual = { Color = Color3.fromRGB(18, 95, 7), Image = 138730920504021, MaxWaves = 30 },
	Intermediate = { Color = Color3.fromRGB(216, 45, 48), Image = 128301720523651, MaxWaves = 30 },
	Molten = { Color = Color3.fromRGB(255, 102, 0), Image = 102198937125369, MaxWaves = 35 },
	Fallen = { Color = Color3.fromRGB(0, 89, 255), Image = 18757025100, MaxWaves = 40 },
	Frost = { Color = Color3.fromRGB(81, 137, 242), Image = 89107535866598, MaxWaves = 40 },
	Hardcore = {
		Color = Color3.fromRGB(183, 0, 255),
		Difficulty = "Easy",
		Image = 131350845832048,
		MaxWaves = 45
	},
	Voidcore = {
		Color = Color3.fromRGB(183, 0, 255),
		Difficulty = "Hard",
		Image = 132674199021388,
		MaxWaves = 50
	}
}

local v6 = {
	[Enum2.Gamemode.Survival] = { "Easy", "Casual", "Intermediate", "Molten", "Fallen", "Frost" },
	[Enum2.Gamemode.Hardcore] = { "Hardcore", "Voidcore" }
}

local function isMapValid(data): boolean
	if not data or (data.Skip or data.HideFromLogbook) or data.RemoveFromNormalRotation then
		return false
	end

	for k in data.Gamemodes do
		if tbl.find(v3, Enum2.Gamemode.ToString(k)) then
			return true
		end
	end

	return false
end

local function getMapData(childName: string) -- 2 equivalent calls inferred from this helper
	local folder = content2:FindFirstChild(childName)

	if not folder then
		return nil
	end

	if folder:IsA("Folder") then
		local Data = require(folder.Data)
		return Data
	end

	local module = require(folder)

	return module
end

local function getMaps()
	local maps = {}

	for _, child in content2:GetChildren() do
		if isMapValid(getMapData(child.Name)) then -- inferred equivalent call
			tbl.insert(maps, child.Name)
		end
	end

	return maps
end

local function getEnemyStats(childName: string)
	local v7 = v2[childName]

	if v7 == nil then
		local child = content:FindFirstChild(childName)
		local stats = child and child:FindFirstChild("Stats")

		if not (stats and stats:IsA("ModuleScript")) then
			v2[childName] = v
			return nil
		end

		local success, result = pcall(require, stats)

		if success then
			v2[childName] = result
			return result
		end

		warn(`Failed to read logbook enemy stats for {childName}: {result}`)
		v2[childName] = v
		return nil
	else
		return if v7 ~= v then v7 else nil
	end
end

local function usesLegacyEnemyModel(childName: string, enemyStats): boolean -- 1 equivalent call inferred from this helper
	return Icons.LegacyEnemies[childName] ~= nil
		and Icons.Enemies[childName] == nil
		and enemyStats ~= nil
		and (enemyStats.Archived == true or enemyStats.Removed == true)
end

local function hasCurrentEnemyWithDisplayName(p: string, displayName: string): boolean -- 1 equivalent call inferred from this helper
	return displayName ~= p and content:FindFirstChild(displayName) ~= nil
end

local function getCanonicalEnemyName(p: string) -- 3 equivalent calls inferred from this helper
	local enemyStats = getEnemyStats(p)
	local displayName = enemyStats and enemyStats.DisplayName

	if typeof(displayName) == "string" and hasCurrentEnemyWithDisplayName(p, displayName) then -- inferred equivalent call
		return displayName
	end

	return p
end

local function mergeGameModes(options, gameModesDisplayOverride)
	local mergeList = tbl.mergeList(options or {}, gameModesDisplayOverride or {})

	local mergeSet = {}
	local v7 = {}

	for _, merge in ipairs(mergeList) do
		if typeof(merge) ~= "string" or mergeSet[merge] then
			continue
		end

		mergeSet[merge] = true
		tbl.insert(v7, merge)
	end

	return v7
end

local function getBestTime(bestTime)
	local minValue = 1e999

	for _, item in pairs(bestTime) do
		minValue = math.min(minValue, item)
	end

	if minValue == 1e999 then
		return "N/A"
	end

	local v7 = math.floor(minValue / 86400)
	local v8 = math.floor(minValue % 86400 / 3600)
	local v9 = math.floor(minValue % 3600 / 60)
	local v10 = math.floor(minValue % 60)

	if v7 > 0 then
		return string.format("%02d:%02d:%02d:%02d", v7, v8, v9, v10)
	end

	if v8 > 0 then
		return string.format("%02d:%02d:%02d", v8, v9, v10)
	end

	return string.format("%02d:%02d", v9, v10)
end

return function()
	local v7, v8 = useViewEnabled("LogBook")
	local v9 = useFFlag("logbook.enabled", true, { enabled = v7 })

	local v10 = useCache("ProgressionStats.Maps", {})
	local achievements = useCache("Achievements", {})
	local flair2 = useCache("Equipped.Flair", nil)

	local state, setState = useState("Selection")
	local state2, setState2 = useState("Enemies")

	local v11, sortedAchievements = useAchievements(achievements)

	local state3, setState3 = useState(nil)
	local state4, setState4 = useState(nil)
	local state5, setState5 = useState(EnemyGameModeLookup.getVersion())

	local v12 = useSandboxUnlock("Maps")
	local v13 = useSandboxUnlock("Enemies")

	local v14 = useMemo(function()
		return getMaps()
	end, {})

	local v15 = useSound("Logbook Open")
	local v16 = useSound("Logbook Select")
	local v17 = useSound("Page Left")
	local v18 = useSound("Page Right")

	local onClose = useCallback(function()
		v8("Hotbar")
	end, {})

	if not v9 and v7 then
		task.defer(onClose)
	end

	useEffect(function()
		if v7 then
			v15()
		end
	end, { v7 })

	useEffect(function()
		return EnemyGameModeLookup.subscribe(function(p)
			setState5(p)
		end)
	end, {})

	local onBack = useCallback(function()
		v17()

		setState3(nil)
		setState4(nil)

		setState("Selection")
	end, {})

	local onEnemySelected = useCallback(function(p)
		v16()
		setState3(p)
		setState("Information")
	end, {})

	local onLockedEnemySelected = useCallback(function()
		ViewController:notifyError("You have not unlocked this enemy.")
	end, {})

	local onMapSelected = useCallback(function(p: string)
		v16()
		setState4(p)
		setState("Selection")
	end, {})

	local onTabSelected = useCallback(function(p: string)
		if p == state2 then
			return
		end

		if p == "Maps" then
			v18()
		else
			v17()
		end

		setState3(nil)
		setState4(nil)

		setState("Selection")
		setState2(p)
	end, { state2 })

	local onAchievementClaim = useCallback(function(p: string)
		local v19, v20 = channel2:invokeServer("Claim", p)

		if v19 then
			ViewController:notify(`You have claimed the achievement "{p}"!`)
		else
			ViewController:notifyError(v20)
		end
	end, {})

	local onFlairEquip = useCallback(function(p: string)
		local v19 = v11[p]

		if not v19 then
			return
		end

		local flair = v19.flair or p
		local v20 = flair == flair2
		local v21, v22

		if v20 then
			v21, v22 = channel:InvokeServer("Unequip", "Flair", flair)
		else
			v21, v22 = channel:InvokeServer("Equip", "Flair", flair)
		end

		if v21 then
			ViewController:notify(`You have {v20 and "unequipped" or "equipped"} the title "{flair}"!`)
		else
			ViewController:notifyError(v22)
		end
	end, { v11, flair2 })

	local v19 = useCallback(function(childName: string)
		local mapData = getMapData(childName) -- inferred equivalent call

		if not mapData then
			return nil
		end

		local v19 = v10[childName] or { progress = {}, bestTime = {}, wins = 0, losses = 0 }

		local wins = v19.wins
		local losses = v19.losses

		local modes = {}
		local scores = {
			{ name = "Wins", value = wins },
			{ name = "Losses", value = losses },
			{
				name = "W/L Ratio",
				value = not (losses > 0) and "N/A" or string.format("%.1f", wins / losses)
			},
			{ name = "Best Time", value = getBestTime(v19.bestTime) }
		}

		if mapData.Gamemodes[1] then
			warn(`Map {childName} has invalid gamemode data`, mapData)
		end

		for k in mapData.Gamemodes do
			local str = Enum2.Gamemode.ToString(k)
			local v20 = v6[k]

			if not (str and v20) then
				continue
			end

			for _, name in v20 do
				local v21 = v5[name]

				if not v21 then
					continue
				end

				local difficulty = v21.Difficulty or name
				local v22 = v19.progress[`{str}/{difficulty}`] or 0

				local maxWaves = v21.MaxWaves
				local wave = maxWaves * v22

				tbl.insert(modes, {
					name = name,
					color = v21.Color,
					icon = v21.Image,
					wave = wave,
					maxWave = maxWaves
				})
			end
		end

		if next(modes) then
			return {
				name = childName,
				locked = v12[childName] ~= true,
				icon = mapData.ImageID or "rbxassetid://15913919212",
				difficulty = mapData.Difficulty,
				scores = scores,
				modes = modes
			}
		end

		return nil
	end, { v10, v12 })

	return createElement(LogBook, {
		Visible = v7,
		tab = state2,
		page = state,
		flair = flair2,
		selectedEnemy = state3,
		selectedMap = state4,
		onEnemySelected = onEnemySelected,
		onLockedEnemySelected = onLockedEnemySelected,
		onMapSelected = onMapSelected,
		onAchievementClaim = onAchievementClaim,
		onFlairEquip = onFlairEquip,
		onTabSelected = onTabSelected,
		onBack = onBack,
		onClose = onClose,
		maps = useMemo(function()
			local v20 = {}

			for _, v21 in ipairs(v14) do
				local v22 = v19(v21)

				if v22 then
					tbl.insert(v20, v22)
				end
			end

			tbl.sort(v20, function(p, p2): boolean
				if p.locked == p2.locked then
					return p.name < p2.name
				end

				if p.locked then
					return false
				end

				if p2.locked then
					return true
				end

				return p.name < p2.name
			end)

			return v20
		end, { v12, v10 }),
		enemies = useMemo(function()
			local set = {}
			local childNameSet = {}
			local v20 = {}

			for k, v21 in v13 do
				if not v21 then
					continue
				end

				k = getCanonicalEnemyName(k) -- inferred equivalent call
				set[k] = true
			end

			local function addEnemy(childName: string, flag: boolean?)
				if
					v4[childName] and not flag
					or getCanonicalEnemyName(childName) ~= childName -- inferred equivalent call
					or childNameSet[childName]
				then
					return
				end

				if content:FindFirstChild(childName) then
					local enemyStats = getEnemyStats(childName)
					local displayName

					if enemyStats and typeof(enemyStats.DisplayName) == "string" then
						displayName = enemyStats.DisplayName
					else
						displayName = childName
					end

					childNameSet[childName] = true
					local gameModes = mergeGameModes(
						EnemyGameModeLookup.getModes(childName),
						enemyStats and enemyStats.GameModesDisplayOverride
					)

					tbl.insert(v20, {
						name = childName,
						displayName = displayName,
						locked = not set[childName],
						icon = getEnemyIcon(childName) or "rbxassetid://15913919212",
						gameModes = gameModes,
						legacy = usesLegacyEnemyModel(childName, enemyStats) -- inferred equivalent call
					})
				end
			end

			for _, v21 in EnemyGameModeLookup.getAlwaysVisibleLockedEnemyNames() do
				addEnemy(v21)
			end

			for k, v21 in v13 do
				if not v21 then
					continue
				end

				k = getCanonicalEnemyName(k) -- inferred equivalent call
				addEnemy(k, true)
			end

			tbl.sort(v20, function(p, p2): boolean
				if p.locked == p2.locked then
					return p.displayName < p2.displayName
				end

				if p.locked then
					return false
				end

				if p2.locked then
					return true
				end

				return p.displayName < p2.displayName
			end)

			return v20
		end, { v13, state5 }),
		achievements = achievements,
		sortedAchievements = sortedAchievements
	})
end