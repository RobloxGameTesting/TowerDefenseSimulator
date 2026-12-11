local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local state = nil
local v

if RunService:IsRunning() then
	state = ReplicatedStorage:WaitForChild("State")

	v = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
else
	v = {}
	function v.Create(...) end
end

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EvolvedTowerUnlocksUtil = require(ReplicatedStorage.Shared.Modules.EvolvedTowerUnlocksUtil)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local HorizontalUpgrade = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.HorizontalUpgrade)

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local StarCannonStats = require(script.StarCannonStats)
local TimeDilation = require(ReplicatedStorage.Shared.Modules.TimeDilation)
local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)
local TowerInformation = require(script.Parent.TowerInformation)
local TowerRangeRules = require(ReplicatedStorage.Shared.Modules.TowerRangeRules)
local TowerStatResolver = require(ReplicatedStorage.Shared.Modules.TowerStatResolver)
local TowerUpgradeUtils = require(ReplicatedStorage.Shared.Modules.TowerUpgradeUtils)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local VerticalUpgrade = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.VerticalUpgrade)

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)
require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSkill = require(ReplicatedStorage.Client.Interfaces.Hooks.useSkill)

local useTowerReplicatorField = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowerReplicatorField)
local useUserSetting = require(ReplicatedStorage.Client.Interfaces.Hooks.useUserSetting)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useBinding = React.useBinding

local v2 = {
	Cooldown = 5577896365,
	CoordinationDamageBonus = Icons.Coordination,
	Damage = 5577895610,
	Cash = 5547581690,
	Income = 5547581690,
	Range = 5577896808
}

local v3 = { Range = 1, Damage = 2, Cooldown = 3, Limit = 4 }

local function compareStatNames(p: string, p2: string): boolean
	local v4 = v3[p] or 1e999
	local v5 = v3[p2] or 1e999

	if v4 == v5 then
		return p < p2
	end

	return v4 < v5
end

local function noop(_) end

local function noopUpgrade(_: number, _: number?) end

local function noopOption(_: string, _: string, _) end

local function isOptionValueLocked(p, p2: number, path: number?): boolean -- 3 equivalent calls inferred from this helper
	if p.Level and p2 < p.Level then
		return true
	end

	return not TowerUpgradeUtils.matchesPath(p, path)
end

local content = Content("Unit")
local v4 = {}

local function getString(value) -- 4 equivalent calls inferred from this helper
	if typeof(value) == "string" and value ~= "" then
		return value
	end

	return nil
end

local function getDisplayString(value) -- 3 equivalent calls inferred from this helper
	if typeof(value) == "string" then
		return value
	end

	if typeof(value) == "number" or typeof(value) == "boolean" then
		return (tostring(value))
	end

	return nil
end

local function getStatsDisplayName(result, flag: boolean)
	if typeof(result) ~= "table" then
		return nil
	end

	local v5 = result[flag and "Golden" or "Default"] or result.Default

	if typeof(v5) == "table" then
		local str = getString(v5.DisplayName) -- inferred equivalent call

		if str then
			return str
		end

		str = v5.Defaults and v5.Defaults.DisplayName
		str = getString(str) -- inferred equivalent call

		if str then
			return str
		end

		local displayName = result.DisplayName

		if typeof(displayName) == "string" and displayName ~= "" then
			return displayName
		end

		return nil
	end

	return getString(result.DisplayName) -- inferred equivalent call
end

local function getUnitDisplayName(unitNameForQueue, golden: boolean)
	unitNameForQueue = getDisplayString(unitNameForQueue) -- inferred equivalent call

	if not unitNameForQueue or unitNameForQueue == "" then
		return nil
	end

	local formatted = `{unitNameForQueue}:{GameState.GameMode}:{golden}`
	local v5 = v4[formatted]

	if v5 ~= nil then
		return v5 or nil
	end

	local child = content:FindFirstChild(unitNameForQueue)
	local v6 = child and child:FindFirstChild("Stats")
	local statsPVP = child and child:FindFirstChild("Stats-PVP")
	v6 = GameState.GameMode == "PVP" and statsPVP or v6

	local v7 = nil

	if v6 then
		local success, result = pcall(require, v6)

		if success then
			v7 = getStatsDisplayName(result, golden)
		end
	end

	v4[formatted] = v7 or false
	return v7
end

local function getUnitNameForQueue(id, p)
	id = getDisplayString(id) -- inferred equivalent call
	local v5 = id or ""

	local attributes = p.Attributes or {}

	local v6 = tonumber(v5:match("^Unit[_ ](%d+)$"))
	local unitQueues = attributes.UnitQueues

	if v6 and typeof(unitQueues) == "table" then
		local unitQueue = unitQueues[v6]
		local unitName

		if typeof(unitQueue) == "table" then
			unitName = unitQueue.UnitName
			unitName = getString(unitName) -- inferred equivalent call
		end

		if unitName then
			return unitName
		end
	end

	if v5 == "Pistol_Crook" then
		return "Goon1", "Pistol Crook"
	elseif v5 == "Tommy_Crook" then
		return attributes.TommyDrum and "Goon3" or "Goon2", "Tommy Crook"
	end

	local displayString = getDisplayString(attributes.UnitToSend) -- inferred equivalent call

	if displayString and v5 == "Spawn_Military_Base_Units" then
		return displayString
	end

	return v5:gsub("_", " ")
end

local v5 = {
	HiddenDetection = { Name = "Hidden", Icon = "Hidden", Text = "Hidden Detection" },
	FlyingDetection = { Name = "Flying", Icon = "Flying", Text = "Flying Detection" },
	LeadDetection = { Name = "Lead", Icon = "Lead", Text = "Lead Detection" },
	FreezeImmune = { Name = "Freeze Immune", Icon = "FreezeImmune", Text = "Freeze Immunity" },
	StunImmune = { Name = "Stun Immune", Icon = "StunImmune", Text = "Stun Immunity" },
	[Enum2.StatusEffect.FireworkBuff] = {
		Name = "Firework",
		Icon = "FireworkBuff",
		Text = "Firework"
	},
	[Enum2.StatusEffect.Coordination] = {
		Name = "Coordination",
		Icon = "Coordination",
		Text = "Coordination"
	},
	[Enum2.StatusEffect.SharedOptics] = {
		Name = "Shared Optics",
		Icon = "SharedOptics",
		Text = "Shared Optics"
	}
}

local v6 = {
	[Enum2.Modifier.Hidden] = Enum2.StatusEffect.HiddenDetection,
	[Enum2.Modifier.Flying] = Enum2.StatusEffect.FlyingDetection,
	[Enum2.Modifier.Lead] = Enum2.StatusEffect.LeadDetection
}

local color = Color3.fromRGB(170, 170, 170)

local v7 = {
	Cooldown = function(p: number, p2: number)
		return (1 - p / p2) * 100
	end
}

local v8 = {
	Default = true,
	DPS = true,
	["Gun DPS"] = true,
	["Normal DPS"] = true,
	["Regular DPS"] = true,
	["Total DPS"] = true
}

local color2 = Color3.fromRGB(255, 85, 85)

local v9 = {
	[Enum2.TargetingMode.First] = "First Enemy",
	[Enum2.TargetingMode.Last] = "Last Enemy",
	[Enum2.TargetingMode.Strongest] = "Strongest",
	[Enum2.TargetingMode.Weakest] = "Weakest",
	[Enum2.TargetingMode.Closest] = "Closest",
	[Enum2.TargetingMode.Farthest] = "Farthest",
	[Enum2.TargetingMode.Random] = "Random"
}

local function getTargetMode(p: string) -- 1 equivalent call inferred from this helper
	for k, v10 in pairs(v9) do
		if v10 == p then
			return k
		end
	end

	return nil
end

local function formatPercent(p: number) -- 1 equivalent call inferred from this helper
	local v10 = math.round(p * 10) / 10

	if v10 == math.floor(v10) then
		return (tostring(v10))
	end

	return string.format("%.1f", v10)
end

local function getMultiplierPercent(value: number?) -- 1 equivalent call inferred from this helper
	local v10 = ((value or 1) - 1) * 100
	return if not (math.abs(v10) < 0.05) then v10 else nil
end

local function formatSignedPercent(p: number) -- 3 equivalent calls inferred from this helper
	local v10 = p > 0 and "+" or ""
	local v11 = formatPercent(p) -- inferred equivalent call
	return `{v10}{v11}%`
end

local function getUpgradeCostMultiplierText(value: number?) -- 1 equivalent call inferred from this helper
	local v10 = value or 1
	local multiplierPercent = getMultiplierPercent(v10) -- inferred equivalent call

	if not multiplierPercent then
		return nil
	end

	return `<font color="{v10 > 1 and "rgb(255, 96, 96)" or "rgb(71, 255, 15)"}"> ({formatSignedPercent(multiplierPercent)})</font>` -- inferred equivalent call
end

local function getCoordinationDamageBonus(statusEffects) -- 1 equivalent call inferred from this helper
	local v10 = statusEffects and statusEffects[Enum2.StatusEffect.Coordination]

	if type(v10) ~= "table" then
		return 0
	end

	local value = v10.value or v10.Value
	return if type(value) == "number" then value else 0
end

local function getTimeDilationScale(statusEffects) -- 1 equivalent call inferred from this helper
	local v10 = statusEffects and statusEffects[Enum2.StatusEffect.TimeDilation]
	local sanitizeScale = TimeDilation.sanitizeScale
	local v11

	if type(v10) == "table" then
		v11 = v10.value
	end

	return sanitizeScale(v11)
end

local function insertCoordinationDamageBonusStat(reduced, buffedValues)
	local coordinationDamageBonus = (buffedValues.Attributes or {}).CoordinationDamageBonus

	if type(coordinationDamageBonus) ~= "number" or math.abs(coordinationDamageBonus) < 0.05 then
		return
	end

	tbl.insert(reduced, {
		Icon = v2.CoordinationDamageBonus,
		Value = formatSignedPercent(coordinationDamageBonus) -- inferred equivalent call
	})
end

local function getStatBuffData(p: string, value, buffedValue)
	if typeof(value) ~= "number" or typeof(buffedValue) ~= "number" or value == 0 or buffedValue == 0 then
		return nil
	end

	local v10 = v7[p]
	local v11

	if v10 then
		v11 = v10(value, buffedValue)
	else
		v11 = (buffedValue / value - 1) * 100
	end

	if math.abs(v11) < 0.05 then
		return nil
	end

	return { Text = formatSignedPercent(v11), Color = color } -- inferred equivalent call
end

local function getDeltaTable(buffedValues, buffedValues2)
	local deltaTable = {}

	for k, item in pairs(buffedValues2) do
		if type(item) == "table" then
			local v10 = buffedValues[k]

			if type(v10) == "table" then
				local v11 = getDeltaTable(v10, item)

				if next(v11) then
					deltaTable[k] = v11
				end
			else
				deltaTable[k] = item
			end
		elseif buffedValues[k] ~= buffedValues2[k] then
			deltaTable[k] = item
		end
	end

	return deltaTable
end

local function getBuffedValue(data, p: string, p2, value: number?, flag: boolean?, value2: number?)
	if p2 == 0 then
		return p2
	end

	if p == "Cost" then
		if not state then
			return 0
		end

		local v10 = p2 - (data.Discount or 0) / 100 * p2
		local priceScale = state:FindFirstChild("PriceScale")

		if priceScale then
			v10 *= priceScale.Value
		end

		if GameState.IsModifierEnabled("Inflation") then
			v10 = math.round(v10 * 1.5)
		end

		return (math.floor(v10 * (GameRules.Get("UpgradeCostMultiplier") or 1)))
	elseif p == "Range" then
		local v10 = flag == true
		local v11 = p2 * TowerRangeRules.getBuffPercent(data.Range or 0, v10) / 100

		local skillBonus = TowerRangeRules.getSkillBonus(p2 * (value or 0) / 100, v10)
		local v12 = p2 * (data.Scared or 0) / 100

		return TowerRangeRules.applyGlobalMultipliers(
			p2 + v11 + skillBonus - v12,
			GameState.IsModifierEnabled("Fog"),
			GameRules.Get("TowerRangeMultiplier") or 1,
			v10
		)
	else
		if p == "Damage" then
			return p2 + p2 * (data.Damage or 0) / 100
		elseif p == "CoordinationDamageBonus" then
			return p2
		end

		if p ~= "Cooldown" then
			return p2
		end

		local v10 = math.max(data.Cooldown or 0, -90)
		local fatigue = data.Fatigue or 0

		local v11 = p2 - p2 / (v10 / 100 + 1)
		local v12 = p2 - p2 / (1 + fatigue / 100)

		return (math.clamp(TimeDilation.scaleCooldown(p2 - v11 + v12, value2 or 1), 0.02, 1e999))
	end
end

local function getAbilityPrice(price: number?, discount: number?, inflation: boolean?) -- 1 equivalent call inferred from this helper
	if not price then
		return price
	end

	if discount then
		price = math.floor((math.clamp(price - price * (discount / 100), 0, 1e999)))
	end

	if inflation then
		price = math.floor(price * 1.5)
	end

	return price
end

local function getBuffedValues(p, items, p2: number?, flag: boolean?, p3: number?, flag2: boolean?)
	local v10 = flag2 == nil or flag2
	local buffedValues = {}

	for k, item in pairs(items) do
		if type(item) == "table" then
			buffedValues[k] = getBuffedValues(p, items[k], p2, flag, p3, false)
		elseif type(item) == "number" then
			local v11

			if v10 then
				v11 = p2
			end

			local v12

			if v10 then
				v12 = p3
			end

			buffedValues[k] = math.floor(getBuffedValue(p, k, item, v11, flag, v12) * 100) / 100
		else
			buffedValues[k] = item
		end
	end

	return buffedValues
end

local function getDpsDisplayCalculator(value)
	if type(value) == "function" then
		return value
	end

	if type(value) ~= "table" then
		return nil
	end

	for _, v10 in { "Calculate", "Calculation", "Calculator", "Formula", "Value", 1 } do
		local v11 = value[v10]

		if type(v11) == "function" then
			return v11
		end
	end

	return nil
end

local function getSelectedOptions(options)
	local selectedsByName = {}

	for _, v10 in options or {} do
		if v10.Name then
			selectedsByName[v10.Name] = v10.Selected
		end
	end

	return selectedsByName
end

local function optionValueMatches(items, p): boolean -- 3 equivalent calls inferred from this helper
	if type(items) ~= "table" then
		return items == p
	end

	for _, item in pairs(items) do
		if item == p then
			return true
		end
	end

	return false
end

local function dpsOptionRuleMatches(option, options)
	if type(option) ~= "table" then
		return true
	end

	if option.Name then
		if type(option.Name) == "table" then
			for _, v10 in pairs(option.Name) do
				if optionValueMatches(option.Value, options[v10]) then -- inferred equivalent call
					return true
				end
			end

			return false
		end

		return optionValueMatches(option.Value, options[option.Name]) -- inferred equivalent call
	end

	for k, v10 in pairs(option) do
		if not optionValueMatches(v10, options[k]) then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function shouldShowDpsDisplay(data, p, p2)
	if type(data) ~= "table" then
		return true
	end

	if data.Visible == nil then
		return (dpsOptionRuleMatches(data.Option or data.Options, p.Options or {}))
	end

	if type(data.Visible) ~= "function" then
		return data.Visible == true
	end

	local success, result = pcall(data.Visible, p, p2)

	if success then
		return result == true
	end

	warn(`Failed to evaluate DPS display visibility: {result}`)
	return false
end

local function getDpsDisplayIcon(value: string, p)
	if type(p) == "table" and p.Icon then
		if type(p.Icon) == "string" and type(Icons[p.Icon]) == "string" then
			return Icons[p.Icon]
		end

		return p.Icon
	else
		if v8[value] then
			return Icons.Attack
		end

		local v10 = string.lower(value)

		if v10:find("burn", 1, true) or v10:find("fire", 1, true) then
			return Icons.FireImmune
		end

		if
			v10:find("explosion", 1, true)
			or v10:find("splash", 1, true)
			or v10:find("bomb", 1, true)
			or v10:find("missile", 1, true)
			or v10:find("rocket", 1, true)
			or v10:find("cluster", 1, true)
		then
			return Icons.ExplosionDamage
		end

		if
			v10:find("poison", 1, true)
			or v10:find("toxic", 1, true)
			or v10:find("slime", 1, true)
			or v10:find("thorns", 1, true)
		then
			return Icons.Slime
		end

		if v10:find("bee", 1, true) or v10:find("sting", 1, true) then
			return Icons.Bee
		end

		if
			v10:find("freeze", 1, true)
			or v10:find("frost", 1, true)
			or v10:find("ice", 1, true)
			or v10:find("chill", 1, true)
		then
			return Icons.FreezeImmune
		end

		if v10:find("stun", 1, true) or v10:find("shock", 1, true) then
			return Icons.StunImmune
		end

		return Icons.Attack
	end
end

local function isTotalDpsName(value: string): boolean -- 5 equivalent calls inferred from this helper
	return string.lower(value):find("total dps", 1, true) ~= nil
end

local function isDefaultDpsName(value: string): boolean -- 1 equivalent call inferred from this helper
	return value == "Default" or value == "DPS" or value == "Gun DPS" or value == "Normal DPS" or value == "Regular DPS"
end

local function dpsDisplaySortGroup(value: string): number
	if isDefaultDpsName(value) then -- inferred equivalent call
		return 0
	end

	if isTotalDpsName(value) then -- inferred equivalent call
		return 2
	end

	return 1
end

local function getDpsDisplayTooltip(value: string, p, p2, p3)
	if type(p) == "table" and p.Tooltip then
		if type(p.Tooltip) ~= "function" then
			return p.Tooltip
		end

		local success, result = pcall(p.Tooltip, p2, p3)

		if success then
			return result
		end

		warn(`Failed to calculate {value} tooltip: {result}`)
	end

	return if value == "Default" then "Default DPS" else value
end

local function formatDpsValue(result) -- 1 equivalent call inferred from this helper
	if type(result) == "number" and result == result and result ~= 1e999 and result ~= -1e999 then
		return math.floor(result * 100 + 0.5) / 100
	end

	return nil
end

local function insertDpsDisplayEntry(dpsDisplayStats, name: string, data, p, p2)
	if not shouldShowDpsDisplay(data, p2, p) then
		return
	end

	local dpsDisplayCalculator = getDpsDisplayCalculator(data)

	if not dpsDisplayCalculator then
		return
	end

	local success, result = pcall(dpsDisplayCalculator, p, p2)

	if not success then
		warn(`Failed to calculate {name}: {result}`)
		return
	end

	local v10 = formatDpsValue(result) -- inferred equivalent call

	if not v10 or v10 == 0 then
		return
	end

	local insert = tbl.insert
	local v11 = {
		Name = name,
		Icon = getDpsDisplayIcon(name, data),
		Tooltip = getDpsDisplayTooltip(name, data, p, p2),
		TextColor3 = 0,
		PulseColor3 = 0,
		Value = 0
	}
	local textColor

	if isTotalDpsName(name) then -- inferred equivalent call
		textColor = color2
	end

	v11.TextColor3 = textColor
	local pulseColor

	if isTotalDpsName(name) then -- inferred equivalent call
		pulseColor = color2
	end

	v11.PulseColor3 = pulseColor
	v11.Value = v10
	insert(dpsDisplayStats, v11)
end

local function getDpsDisplayStats(DPS_Display, buffedValues, options, damage: number?, level: number?, path: number?)
	local dpsDisplayStats = {}

	if type(DPS_Display) ~= "table" then
		return dpsDisplayStats
	end

	local v10 = {
		Options = getSelectedOptions(options or {}),
		SourceStats = buffedValues,
		DamageBuff = damage,
		Level = level,
		Path = path
	}

	local v11 = {}
	local set = {}
	local function addEntry(name, default, value: number?) -- 1 equivalent call inferred from this helper
		if (type)(name) ~= "string" or set[name] then
			return
		end

		set[name] = true
		tbl.insert(v11, {
			Name = name,
			Data = default,
			Order = value or 1e999
		})
	end

	if DPS_Display.Default then
		addEntry("Default", DPS_Display.Default, 0) -- inferred equivalent call
	end

	for i, item in ipairs(DPS_Display) do
		if not (type(item) == "table" and item.Name) then
			continue
		end

		local name = item.Name

		if type(name) ~= "string" or set[name] then
			continue
		end

		set[name] = true
		tbl.insert(v11, {
			Name = name,
			Data = item,
			Order = i or 1e999
		})
	end

	for k, item in pairs(DPS_Display) do
		if type(k) ~= "string" or k == "Default" or type(k) ~= "string" or set[k] then
			continue
		end

		set[k] = true
		tbl.insert(v11, { Name = k, Data = item, Order = 1e999 })
	end

	tbl.sort(v11, function(p, p2): boolean
		local name = p.Name
		local v12 = (name == "Default" or name == "DPS" or name == "Gun DPS" or name == "Normal DPS" or name == "Regular DPS")
			and 0
			or not isTotalDpsName(name) and 1 -- inferred equivalent call
			or 2

		local name2 = p2.Name
		local v13 = (name2 == "Default" or name2 == "DPS" or name2 == "Gun DPS" or name2 == "Normal DPS" or name2 == "Regular DPS")
			and 0
			or not isTotalDpsName(name2) and 1 -- inferred equivalent call
			or 2

		if v12 ~= v13 then
			return v12 < v13
		end

		if p.Order == p2.Order then
			return p.Name < p2.Name
		end

		return p.Order < p2.Order
	end)

	for _, v12 in ipairs(v11) do
		insertDpsDisplayEntry(dpsDisplayStats, v12.Name, v12.Data, buffedValues, v10)
	end

	return dpsDisplayStats
end

local function getPathCount(p) -- 1 equivalent call inferred from this helper
	local maxValue = 0

	for i = 1, #p.Upgrades do
		local upgrade = p.Upgrades[i]

		if upgrade[1] then
			maxValue = math.max(maxValue, #upgrade)
		end
	end

	return maxValue
end

local function getPathStats(p, p2: number, p3: number?)
	local v10 = {}
	TowerStatResolver.mergeStats(v10, p.Defaults)

	if p2 < 1 then
		return v10, nil, false
	end

	local v11 = false
	local v12 = nil

	for i = 1, p2 do
		v12 = p.Upgrades[i]

		if v12 and v12[1] then
			if p3 then
				v12 = v12[p3]
			else
				v12 = nil
			end

			v11 = true
		end

		if not v12 then
			return nil, nil, v11
		end

		TowerStatResolver.mergeStats(v10, v12.Stats)
	end

	return v10, v12, v11
end

local function getPathChanges(buffs, p, level: number, p2: number?, value: number?, p3: number?, boostImmune: boolean?, timeDilationScale: number?)
	local function purgeRichText(value2: string)
		return (value2:gsub("<[^>]+>", ""))
	end

	local function replaceArrow(value2: string) -- 1 equivalent call inferred from this helper
		return (value2:gsub("->", "→"):gsub(">", "→"))
	end

	local function processLegacyText(p4) -- 4 equivalent calls inferred from this helper
		if p4 == nil then
			return ""
		end

		return replaceArrow(tostring(p4):gsub("<[^>]+>", "")) -- inferred equivalent call
	end

	local v10, _, v11 = getPathStats(p, level, p2)

	if not v10 then
		return nil
	end

	local v12, v13, v14 = getPathStats(p, level + 1, p2)

	if not v12 then
		local v15
		v10, v15, v11 = getPathStats(p, level - 1, p2)
		v12, v13, v14 = getPathStats(p, level, p2)
	end

	if p2 and p2 > 1 and not (v11 or v14) or not (v10 and v12 and v13) then
		return nil
	end

	local buffedValues = getBuffedValues(buffs, v10, p3, boostImmune, timeDilationScale)

	local buffedValues2 = getBuffedValues(buffs, v12, p3, boostImmune, timeDilationScale)

	local buffedValues3 = getBuffedValues(buffs, v13, p3, boostImmune, timeDilationScale)

	local deltaTable = getDeltaTable(buffedValues, buffedValues2)
	local stats = {}

	if deltaTable.Detections and next(deltaTable.Detections) then
		for k, detection in pairs(deltaTable.Detections) do
			local v15 = v5[v6[k] or k]

			if not v15 then
				continue
			end

			local icon = Icons[v15.Icon]

			if icon and detection == true then
				tbl.insert(stats, { Icon = icon, Text = v15.Text })
			end
		end
	end

	local v15 = {}

	for k, v16 in pairs(deltaTable) do
		local typeName = typeof(v16)

		if typeName ~= "table" and typeName ~= "boolean" and Icons[k] then
			tbl.insert(v15, k)
		end
	end

	tbl.sort(v15, compareStatNames)

	for _, v16 in v15 do
		local v17 = deltaTable[v16]
		local icon = Icons[v16]

		local buffedValue = buffedValues[v16]
		local v18

		if buffedValue then
			v18 = `{buffedValue} → {v17}`
		else
			v18 = `{v17}`
		end

		tbl.insert(stats, { Icon = icon, Text = processLegacyText(v18) }) -- inferred equivalent call
	end

	if buffedValues2.Extras then
		for _, extra in ipairs(buffedValues2.Extras) do
			tbl.insert(stats, { Text = processLegacyText(extra) }) -- inferred equivalent call
		end
	end

	if buffedValues3.Tooltips then
		for _, tooltip in ipairs(buffedValues3.Tooltips) do
			local v16 = {
				Text = processLegacyText(tooltip.ButtonText), -- inferred equivalent call
				Expand = {}
			}

			for _, v17 in ipairs(tooltip.Content) do
				if v17.Text then
					tbl.insert(v16.Expand, processLegacyText(v17.Text)) -- inferred equivalent call
				end
			end

			tbl.insert(stats, v16)
		end
	end

	return {
		Level = level,
		MaxLevel = #p.Upgrades,
		Name = buffedValues3.Title,
		Icon = buffedValues3.Image,
		Cost = buffedValues3.Cost,
		CostModifierText = getUpgradeCostMultiplierText(value), -- inferred equivalent call
		Stats = stats
	}
end

local function getCurrentStats(p, p2: number, path: number?)
	local currentStats = {}
	TowerStatResolver.mergeStats(currentStats, p.Defaults)

	if p2 < 1 then
		return currentStats
	end

	for i = 1, p2 do
		local v10 = p.Upgrades[i]

		if v10 and v10[1] then
			if path then
				v10 = v10[path]
			else
				v10 = nil
			end
		end

		if not v10 then
			break
		end

		TowerStatResolver.mergeStats(currentStats, v10.Stats)
	end

	return currentStats
end

return React.memo(function(props, ...)
	local alignment = props.Alignment
	local owns = props.Owns or not props.OwnerName
	local visible = props.Visible == nil or props.Visible
	local playerCash = props.PlayerCash or useBinding(0)
	local path = props.Path
	local options = props.Options or {}
	local buffs = props.Buffs or {}
	local tower = props.Tower or "Commander"
	local golden = props.Golden or false
	local damage = props.Damage or 0
	local cash = props.Cash
	local spent = props.Spent or 0
	local ammo = props.Ammo or 0
	local maxAmmo = props.MaxAmmo or 0
	local model = props.Model
	local name = model and model.Name
	local unsellable = props.Unsellable == true

	local towerExp = useCache("TowerExp", {})
	local v10 = useGameRule("ProgressionDisabled", false)
	local v11 = useGameRule("UpgradeCostMultiplier", 1)
	local v12 = useGameRule("TowerRangeMultiplier", 1)

	local onAbility = owns and props.OnAbility or noop
	local onUpgrade = owns and props.OnUpgrade or noopUpgrade
	local onSell = owns and props.OnSell or noop
	local onTarget = owns and props.OnTarget or noop
	local onOption = owns and props.OnOption or noopOption

	local v13 = useUserSetting("Prefer Vertical Upgrades")
	local towerAmmo, v14 = useBinding(ammo)
	local towerMaxAmmo, v15 = useBinding(maxAmmo)
	local v16 = useTowerReplicatorField(model, "StarCannonPhase")
	local ammoText = useMemo(function()
		if v16 == nil then
			return nil
		end

		if v16 == Enum2.StarCannonPhases.Rebooting then
			return "Rebooting"
		end

		if v16 == Enum2.StarCannonPhases.Windup then
			return "Firing"
		end

		return React.joinBindings({ towerAmmo, towerMaxAmmo }):map(function(list)
			local v17 = math.clamp(list[1] / math.max(1, list[2]), 0, 1)
			return string.format("%d%%", (math.floor(v17 * 100)))
		end)
	end, { v16 or false, towerAmmo, towerMaxAmmo })
	local towerAsset = useMemo(function()
		return assert(Troops(tower), `Tower {tower} does not exist`)
	end, { tower })
	local towerDisplayName = props.TowerDisplayName or towerAsset.Properties.DisplayName or tower
	local boostImmune = TowerRangeRules.isBoostImmune(towerAsset)

	local towerInformationEnabled, v17 = useBinding(false)

	useEffect(function()
		if not visible then
			v17(false)
		end
	end, { visible })

	local v18 = useMemo(function()
		if golden then
			return assert(towerAsset.Stats.Golden, `Tower {tower} does not have golden stats`)
		end

		return towerAsset.Stats.Default
	end, { golden, towerAsset })
	local v19 = useMemo(function()
		local v19 = {}

		for _, v20 in v18.Defaults.Abilities or {} do
			if not (v20.ExcludeModes and tbl.find(v20.ExcludeModes, props.gameMode)) then
				tbl.insert(v19, v20)
			end
		end

		return v19
	end, { v18, props.gameMode })

	local v20 = math.clamp(props.Level or 0, 0, #v18.Upgrades)
	local v21 = useMemo(function()
		return { TowerExp = towerExp }
	end, { towerExp })

	local function isNextUpgradeLocked(p: number?): boolean -- 2 equivalent calls inferred from this helper
		if v10 or v20 >= #v18.Upgrades then
			return false
		end

		return not EvolvedTowerUnlocksUtil.canAccessUpgrade(v21, tower, v20 + 1, p)
	end

	local function getNextUpgradePath(p: number) -- 2 equivalent calls inferred from this helper
		local upgrade = v18.Upgrades[v20 + 1]
		return if upgrade and upgrade[1] then p else nil
	end

	local towerActiveStats, v22 = useBinding({
		Level = v20,
		TotalCost = spent,
		TotalDamage = damage,
		TotalCash = cash
	})

	local coordinationDamageBonus = getCoordinationDamageBonus(props.StatusEffects) -- inferred equivalent call
	local timeDilationScale = getTimeDilationScale(props.StatusEffects) -- inferred equivalent call

	local towerStats = useMemo(function()
		local currentStats = getCurrentStats(v18, v20, path)
		currentStats.Attributes = tbl.merge({}, currentStats.Attributes or {}, {
			CoordinationDamageBonus = coordinationDamageBonus
		})

		return currentStats
	end, { v18, path, v20, coordinationDamageBonus })
	local cashOnly

	if cash == nil then
		cashOnly = false
	else
		cashOnly = (towerStats.Damage or 0) == 0
	end

	local v23 = useMemo(function()
		if v18.Defaults.Sellback then
			return v18.Defaults.Sellback()
		end

		return 1 / 3
	end, { v18 })

	local v24 = 1

	local v25 = useGameRule("SkillsEnabled", true)
	local v26 = useGameRule("Skills", {})

	local v27 = useTowerReplicatorField(model, "OwnerId")

	local _, v28 = useSkill(Enum2.SkillTreeNode.EnhancedOptics, v27)
	local _, v29 = useSkill(Enum2.SkillTreeNode.ResellValue, v27)
	local _, v30 = useSkill(Enum2.SkillTreeNode.ExpandedBarracks, v27)
	local v31 = 0

	if v25 then
		v31 = v26.EnhancedOptics and (v28 or 0) or v31

		if v26.ExpandedBarracks then
			v24 -= v30 / 100
		end

		if v26.ResellValue then
			v23 += v29 / 100
		end
	end

	local v32

	if props.IsFullRefund then
		v32 = spent
	else
		v32 = spent * v23
	end

	local towerSellValue, v45 = useBinding(v32)

	local v46 = alignment or v13 and not VRService.VREnabled and "Vertical" or "Horizontal"

	local topUpgradePath = useMemo(function()
		local pathChanges = getPathChanges(buffs, v18, v20, 1, v11, v31, boostImmune, timeDilationScale)

		if not pathChanges then
			return pathChanges
		end

		local locked

		if path and path > 0 and path ~= 1 then
			locked = true
		else
			locked = isNextUpgradeLocked(getNextUpgradePath(1)) -- inferred equivalent call
		end

		pathChanges.Locked = locked

		return pathChanges
	end, {
		buffs,
		v18,
		v20,
		path,
		v21,
		tower,
		v10,
		v11,
		v12,
		v31,
		boostImmune,
		timeDilationScale
	})

	local bottomUpgradePath = useMemo(function()
		if getPathCount(v18) < 2 then -- inferred equivalent call
			return nil
		end

		local pathChanges = getPathChanges(buffs, v18, v20, 2, v11, v31, boostImmune, timeDilationScale)

		if not pathChanges then
			return nil
		end

		local locked

		if path and path > 0 and path ~= 2 then
			locked = true
		else
			locked = isNextUpgradeLocked(getNextUpgradePath(2)) -- inferred equivalent call
		end

		pathChanges.Locked = locked

		return pathChanges
	end, {
		buffs,
		v18,
		v20,
		path,
		v21,
		tower,
		v10,
		v11,
		v12,
		v31,
		boostImmune,
		timeDilationScale
	})

	useEffect(function()
		v22({ Level = v20, TotalCost = spent, TotalDamage = damage, TotalCash = cash })
		local v49

		if props.IsFullRefund then
			v49 = spent
		else
			v49 = spent * v23
		end

		v45(v49)
		v14(ammo)
		v15(maxAmmo)
	end, { v20, spent, damage, cash, path, ammo, maxAmmo, props.IsFullRefund })
	local v49

	if path and path > 0 then
		v49 = string.char(96 + path)
	end

	local v50

	if path then
		v50 = `{v20}{v49}`
	else
		v50 = tonumber(v20)
	end

	local onClose = useCallback(function()
		v17(false)
	end, {})

	local toggleInformation = useCallback(function()
		v17(not towerInformationEnabled:getValue())
	end, {})

	local onTarget2 = useCallback(function(p: string)
		onTarget(getTargetMode(p)) -- inferred equivalent call
	end, { onTarget })

	local onUpgrade2 = useCallback(function(flag: boolean, flag2: boolean)
		if not owns then
			v.Create({
				Text = "You can only upgrade your tower!",
				Color = Color3.fromRGB(236, 0, 0)
			})

			return
		end

		if not flag then
			v.Create({ Text = "You cannot afford this upgrade!", Color = Color3.fromRGB(255, 0, 0) })

			return
		end

		if v20 >= #v18.Upgrades then
			v.Create({
				Text = "Your tower is already max level!",
				Color = Color3.fromRGB(255, 0, 0)
			})

			return
		end

		local v55 = flag2 and bottomUpgradePath or topUpgradePath
		local cost = v55 and v55.Cost or 0
		local upgrade = v18.Upgrades[v20 + 1]
		onUpgrade(cost, upgrade and upgrade[1] and (flag2 and 2 or 1) or nil)
	end, { owns, v20, v18, bottomUpgradePath, topUpgradePath, onUpgrade })

	local onSell2 = useCallback(function()
		if owns then
			onSell()
		else
			v.Create({ Text = "You can only sell your tower!", Color = Color3.fromRGB(236, 0, 0) })
		end
	end, { owns, onSell })

	local damageStats = useMemo(function()
		if tower == "Star Cannon" then
			return StarCannonStats.get(towerStats, ammo, buffs.Damage)
		end

		return nil
	end, {
		tower,
		towerStats,
		ammo,
		buffs.Damage or 0
	})

	local towerStats2 = useMemo(function()
		local buffedValues = getBuffedValues(buffs, towerStats, v31, boostImmune, timeDilationScale)

		local reduced = tbl.reduce(buffedValues, function(p, p2, p3)
			if v2[p3] then
				local buffedValue = getBuffedValue(buffs, p3, towerStats[p3], v31, boostImmune, timeDilationScale)

				local statBuffData = getStatBuffData(p3, towerStats[p3], buffedValue)
				tbl.insert(p, {
					Icon = v2[p3],
					Value = p2,
					BuffText = statBuffData and statBuffData.Text,
					BuffColor = statBuffData and statBuffData.Color
				})
			end

			return p
		end, {})

		if damageStats then
			for i = #damageStats, 1, -1 do
				tbl.insert(reduced, 1, damageStats[i])
			end
		end

		insertCoordinationDamageBonusStat(reduced, buffedValues)
		return reduced
	end, {
		buffs,
		towerStats,
		v12,
		v31,
		boostImmune,
		timeDilationScale,
		damageStats or false
	})

	local properties = towerAsset.Properties or {}
	local v58 = properties.SkinData and properties.SkinData[name or "Default"]
	local preview = properties.Preview or {}
	local icon

	if v58 and v58.Icon ~= 0 then
		icon = v58.Icon
	else
		icon = preview.Icon
	end

	local createElement2 = React.createElement
	local fragment = React.Fragment
	local children = {
		mobile = createElement("TextLabel", {
			Visible = props.Model ~= nil and props.Visible == false and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -95 * useScale(2, nil, true)),
			Size = UDim2.new(0.5, 0, 0, 20),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = "Double Tap to Place",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextStrokeTransparency = 0.8,
			TextWrapped = true
		}),
		towerInformation = 0,
		upgrades = 0
	}

	local towerInformation = towerAsset.TowerInformation

	if towerInformation then
		local v64 = {
			plotData = golden and towerAsset.TowerInformation.Golden and towerAsset.TowerInformation.Golden[v50] or towerAsset.TowerInformation[v50] or towerAsset.TowerInformation[0],
			upgradeOptions = towerAsset.UpgradeOptions or nil,
			towerAsset = towerAsset,
			towerIcon = icon,
			towerModel = model,
			towerName = towerDisplayName,
			towerRole = 0,
			towerSkin = 0,
			towerStats = 0,
			damageStats = 0,
			statusEffects = 0,
			towerInformationEnabled = 0,
			level = 0,
			path = 0,
			onClose = 0
		}
		local towerRole

		if properties.Role then
			towerRole = Enum2.TowerRole.ToString(properties.Role)
		end

		v64.towerRole = towerRole

		v64.towerSkin = name
		v64.towerStats = towerStats
		v64.damageStats = damageStats
		v64.statusEffects = props.StatusEffects
		v64.towerInformationEnabled = towerInformationEnabled
		v64.level = v20
		v64.path = path
		v64.onClose = onClose
		towerInformation = createElement(TowerInformation, v64)
	end

	children.towerInformation = towerInformation

	children.upgrades = createElement(
		visible and (v46 == "Vertical" and VerticalUpgrade or HorizontalUpgrade) or React.Fragment,
		{
			Visible = visible,
			Valid = props.Valid,
			TowersSelection = props.TowersSelection,
			TowersSelectionAmount = props.TowersSelectionAmount,
			TowersSelected = props.TowersSelected,
			TowerName = tower,
			TowerDisplayName = towerDisplayName,
			TowerModel = model,
			UID = props.UID,
			TowerLevel = v20,
			TowerPath = path,
			Hologram = props.Hologram,
			PlayerCash = playerCash,
			TowerInformationEnabled = towerInformationEnabled,
			ToggleInformation = toggleInformation,
			TowerTarget = v9[props.Target],
			hideTargetingMode = towerStats.HideTargetingMode,
			TowerDetections = useMemo(function()
				local v66 = {}
				local nameSet = {}

				local function addBadge(p: string)
					local v67 = v5[p]

					if not v67 or nameSet[v67.Name] then
						return
					end

					local icon2 = Icons[v67.Icon]

					if icon2 then
						tbl.insert(v66, { Name = v67.Name, Icon = icon2 })
						nameSet[v67.Name] = true
					end
				end

				for k, v67 in towerStats.Detections or {} do
					if v67 then
						addBadge(v6[k] or k)
					end
				end

				for k, _ in props.StatusEffects or {} do
					addBadge(k)
				end

				return v66
			end, { towerStats, props.StatusEffects }),
			TowerActiveStats = towerActiveStats,
			ShowTotalCash = cash ~= nil and not cashOnly,
			CashOnly = cashOnly,
			TowerStats = towerStats2,
			TowerDPSStats = useMemo(function()
				local buffedValues = getBuffedValues(buffs, towerStats, v31, boostImmune, timeDilationScale)

				local properties2 = towerAsset.Properties or {}

				return getDpsDisplayStats(properties2.DPS_Display, buffedValues, options, buffs.Damage, v20, path)
			end, {
				buffs,
				towerStats,
				towerAsset,
				options,
				v20,
				path,
				v12,
				v31,
				boostImmune,
				timeDilationScale
			}),
			TowerSellValue = towerSellValue,
			BuildTowerActions = useCallback(function(data)
				local units = data.Units or {}
				local abilityAmmoStore = data.AbilityAmmoStore or {}
				local disabledAbilities = data.DisabledAbilities or {}
				local globalOptionsCoolDown

				if data.GlobalOptionsCoolDown and data.GlobalOptionsCoolDown > 0 then
					globalOptionsCoolDown = data.GlobalOptionsCoolDown
				end

				local globalOptionsStart = data.GlobalOptionsStart or nil

				local set = {}
				local layoutOrder = 1
				local powers = {}
				local unitSelectors = {}

				for _, option in options do
					if option.QueueName then
						set[option.QueueName:gsub(" ", "_")] = true
					end
				end

				local reduced = tbl.reduce(units, function(p, data2)
					if set[data2.id] then
						return p
					end

					local unitNameForQueue, v70 = getUnitNameForQueue(data2.id, towerStats)

					layoutOrder += 1

					tbl.insert(p, {
						Name = data2.id,
						UnitName = unitNameForQueue,
						DisplayName = getUnitDisplayName(unitNameForQueue, golden) or v70 or unitNameForQueue:gsub("_", " "),
						LayoutOrder = layoutOrder,
						Interval = data2.interval * v24,
						StartTick = data2.started
					})

					return p
				end, {})

				local reduced2 = tbl.reduce(v19, function(p, data2)
					if data2.Level and v20 < data2.Level or not TowerUpgradeUtils.matchesPath(data2, path) then
						return p
					end

					local v70 = abilityAmmoStore[data2.Name .. props.UID] or {}

					layoutOrder += 1

					tbl.insert(p, {
						LayoutOrder = layoutOrder,
						Name = data2.Name,
						DisplayName = data2.DisplayName or data2.Name,
						Description = data2.Description,
						Model = model,
						Price = getAbilityPrice(data2.Price, buffs.Discount, props.Inflation), -- inferred equivalent call
						Icon = TowerAbilityIcons.getIcon(towerAsset, name, data2),
						IconByState = data2.IconByState,
						Level = data2.Level,
						CoolDown = data2.Debounce or 0,
						Interval = v70.interval,
						StartTick = v70.startTick,
						ForcedLocked = disabledAbilities[data2.Name],
						Ammo = v70.ammo,
						MaxAmmo = v70.maxAmmo,
						OnActivated = function()
							return onAbility(data2.Name)
						end
					})

					return p
				end, {})

				for _, option in options do
					if option.QueueName then
						continue
					end

					local v70 = true

					for _, value in option.Values do
						v70 = isOptionValueLocked(value, v20, path) -- inferred equivalent call

						if not v70 then
							break
						end
					end

					if next(option.Values) and v70 then
						continue
					end

					layoutOrder += 1

					local insert = tbl.insert
					local v72 = {
						Name = option.Name,
						LayoutOrder = layoutOrder,
						Level = v20,
						Selected = 0,
						OnSelected = 0,
						Options = 0,
						Interval = 0,
						StartTick = 0
					}
					local selected = nil
					local flag = true

					for k, value in option.Values do
						if value.Value == option.Selected then
							selected = k
							flag = false
							break
						end
					end

					if flag then
						selected = 1
					end

					v72.Selected = selected

					function v72.OnSelected(_, p)
						onOption(option.Name, p.Name, p.Value)
					end

					v72.Options = tbl.reduce(option.Values, function(p, data2)
						tbl.insert(p, {
							Name = data2.Name,
							Icon = data2.Icon,
							Level = data2.Level,
							Locked = isOptionValueLocked(data2, v20, path), -- inferred equivalent call
							Value = data2.Value,
							Tooltip = data2.Tooltip
						})

						return p
					end, {})

					v72.Interval = globalOptionsCoolDown
					v72.StartTick = globalOptionsCoolDown and globalOptionsStart
					insert(powers, v72)

					layoutOrder += 1
				end

				for _, option in options do
					if not option.QueueName then
						continue
					end

					local v70 = option.QueueName:gsub(" ", "_")
					local v71 = nil

					for _, unit in ipairs(units) do
						if unit.id == v70 then
							v71 = unit
							break
						end
					end

					if not (v71 or globalOptionsStart and globalOptionsCoolDown) then
						continue
					end

					layoutOrder += 1

					local insert = tbl.insert
					local v73 = {
						Name = option.QueueName,
						LayoutOrder = layoutOrder,
						Level = v20,
						Selected = 0,
						OnSelected = 0,
						HideSelectedName = true,
						HideOptionNames = true,
						Options = 0,
						Interval = 0,
						StartTick = 0
					}
					local selected = nil
					local flag = true

					for k, value in option.Values do
						if value.Value == option.Selected then
							selected = k
							flag = false
							break
						end
					end

					if flag then
						selected = 1
					end

					v73.Selected = selected

					function v73.OnSelected(_, p)
						onOption(option.Name, p.Name, p.Value)
					end

					v73.Options = tbl.reduce(option.Values, function(p, data2)
						tbl.insert(p, {
							Name = data2.Name,
							Icon = data2.Icon,
							Level = data2.Level,
							Locked = isOptionValueLocked(data2, v20, path), -- inferred equivalent call
							Value = data2.Value,
							Tooltip = data2.Tooltip
						})

						return p
					end, {})

					v73.Interval = globalOptionsCoolDown or v71.interval * v24
					v73.StartTick = globalOptionsCoolDown and globalOptionsStart or v71.started
					insert(unitSelectors, v73)
				end

				return {
					Powers = powers,
					Abilities = reduced2,
					UnitSelectors = unitSelectors,
					UnitIndicators = reduced
				}
			end, {
				v19,
				towerAsset,
				name,
				towerStats,
				v20,
				path,
				options,
				props.UID,
				props.Inflation,
				buffs.Discount,
				model,
				golden,
				v24,
				onAbility,
				onOption
			}),
			CanEditTower = owns,
			CanSellTower = not unsellable,
			ShowTowerAmmo = maxAmmo > 0,
			TowerAmmo = towerAmmo,
			TowerMaxAmmo = towerMaxAmmo,
			ammoText = ammoText,
			TopUpgradePath = topUpgradePath,
			BottomUpgradePath = bottomUpgradePath,
			OnTarget = onTarget2,
			OnUpgrade = onUpgrade2,
			OnSell = onSell2
		},
		...
	)
	return createElement2(fragment, {}, children)
end, function(data, data2)
	local v10

	if
		data.Alignment == data2.Alignment
		and data.Owns == data2.Owns
		and data.OwnerName == data2.OwnerName
		and data.Visible == data2.Visible
		and data.PlayerCash == data2.PlayerCash
		and data.Path == data2.Path
		and data.Valid == data2.Valid
	then
		v10 = tbl.shallowCompare(data.Buffs or {}, data2.Buffs or {})

		if v10 then
			if
				data.Tower == data2.Tower
				and data.TowerDisplayName == data2.TowerDisplayName
				and data.Target == data2.Target
				and data.Golden == data2.Golden
				and data.Damage == data2.Damage
				and data.Level == data2.Level
				and data.Cash == data2.Cash
				and data.Spent == data2.Spent
				and data.IsFullRefund == data2.IsFullRefund
				and data.Ammo == data2.Ammo
				and data.MaxAmmo == data2.MaxAmmo
				and data.Model == data2.Model
				and data.Locked == data2.Locked
				and data.Options == data2.Options
				and data.Abilities == data2.Abilities
				and data.UID == data2.UID
				and data.StatusEffects == data2.StatusEffects
				and data.Hologram == data2.Hologram
				and data.TowersSelected == data2.TowersSelected
				and data.TowersSelection == data2.TowersSelection
				and data.TowersSelectionAmount == data2.TowersSelectionAmount
				and data.Unsellable == data2.Unsellable
				and data.Inflation == data2.Inflation
			then
				return data.gameMode == data2.gameMode
			end

			return false
		end
	else
		return false
	end

	return v10
end)