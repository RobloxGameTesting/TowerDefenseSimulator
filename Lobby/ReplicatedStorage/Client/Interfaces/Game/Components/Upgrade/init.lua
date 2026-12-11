local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local isRunning = RunService:IsRunning()

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local state = nil
local v

if isRunning then
	state = ReplicatedStorage:WaitForChild("State")

	v = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
else
	v = {}
	function v.Create(...) end
end

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)

local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local React = require(ReplicatedStorage.Shared.UI.React)
local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)
local TowerStatResolver = require(ReplicatedStorage.Shared.Modules.TowerStatResolver)
local TowerUpgradeUtils = require(ReplicatedStorage.Shared.Modules.TowerUpgradeUtils)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local createElement = React.createElement
local useState = React.useState
local useRef = React.useRef
local useEffect = React.useEffect

local alignments = {
	Horizontal = require(ReplicatedStorage.Client.Interfaces.Game.Components.Upgrade.Alignments.HorizontalUpgrade),
	Vertical = require(ReplicatedStorage.Client.Interfaces.Game.Components.Upgrade.Alignments.VerticalUpgrade)
}

local frozen = tbl.freeze({
	Enum2.TargetingMode.First,
	Enum2.TargetingMode.Last,
	Enum2.TargetingMode.Strongest,
	Enum2.TargetingMode.Weakest,
	Enum2.TargetingMode.Closest,
	Enum2.TargetingMode.Farthest,
	Enum2.TargetingMode.Random
})

local v2 = {
	[Enum2.TargetingMode.First] = "First Enemy",
	[Enum2.TargetingMode.Last] = "Last Enemy",
	[Enum2.TargetingMode.Strongest] = "Strongest",
	[Enum2.TargetingMode.Weakest] = "Weakest",
	[Enum2.TargetingMode.Closest] = "Closest",
	[Enum2.TargetingMode.Farthest] = "Farthest",
	[Enum2.TargetingMode.Random] = "Random"
}

local v3 = {
	HiddenDetection = { Icon = "Hidden", Text = "Hidden Detection" },
	FlyingDetection = { Icon = "Flying", Text = "Flying Detection" },
	LeadDetection = { Icon = "Lead", Text = "Lead Detection" },
	FreezeImmune = { Icon = "FreezeImmune", Text = "Freeze Immunity" },
	StunImmune = { Icon = "StunImmune", Text = "Stun Immunity" }
}

local v4 = {
	["Military Base"] = UDim2.fromScale(0, -0.15),
	["Mecha Base"] = UDim2.fromScale(-0.05, -0.05),
	Pursuit = UDim2.fromScale(0, -0.1),
	["Ace Pilot"] = UDim2.fromScale(-0.025, -0.05)
}

local function getTargetIndex(state2) -- 1 equivalent call inferred from this helper
	local v5 = tostring(state2)

	for i, v6 in ipairs(frozen) do
		if tostring(v6) == v5 then
			return i
		end
	end

	return 1
end

local function checkOwn(flag: boolean, text: string, callback)
	if flag then
		return callback
	end

	return function()
		v.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })
	end
end

local function deepCompare(p, items)
	local result = {}

	for k, item in pairs(items) do
		if type(item) == "table" then
			local v5 = p[k]

			if type(v5) == "table" then
				local v6 = deepCompare(v5, item)

				if next(v6) then
					result[k] = v6
				end
			else
				result[k] = item
			end
		elseif p[k] ~= items[k] then
			result[k] = item
		end
	end

	return result
end

local function applyBuff(data, k: string, item)
	if item == 0 then
		return item
	end

	if k == "Cost" then
		if not state then
			return 0
		end

		local v5 = item - (data.Discount or 0) / 100 * item
		local priceScale = state:FindFirstChild("PriceScale")

		if priceScale then
			v5 *= priceScale.Value
		end

		return (math.floor(v5 * (GameRules.Get("UpgradeCostMultiplier") or 1)))
	elseif k == "Range" then
		local v5 = item + item * (data.Range or 0) / 100 - item * (data.Scared or 0) / 100
		local towerRangeMultiplier = GameRules.Get("TowerRangeMultiplier") or 1

		if towerRangeMultiplier ~= 1 then
			return (math.round(v5 * towerRangeMultiplier))
		end

		return v5
	else
		if k == "Damage" then
			return item + item * (data.Damage or 0) / 100
		end

		if k ~= "Cooldown" then
			return item
		end

		local v5 = math.max(data.Cooldown or 0, -90)
		local fatigue = data.Fatigue or 0

		local v6 = item - item / (v5 / 100 + 1)
		local v7 = item - item / (1 + fatigue / 100)

		return (math.clamp(item - v6 + v7, 0.02, 1e999))
	end
end

local function getCurrentPrice(p: number, p2) -- 1 equivalent call inferred from this helper
	local price = p2.Defaults.Price

	for i = 1, p do
		local upgrade = p2.Upgrades[i]

		if upgrade then
			price += upgrade.Cost
		end
	end

	return price
end

local function applyBuffs(buffs, items)
	for k, item in pairs(items) do
		if type(item) == "table" then
			applyBuffs(buffs, items[k])
		elseif type(item) == "number" then
			items[k] = math.floor(applyBuff(buffs, k, item) * 100) / 100
		end
	end
end

local function getStats(p, p2: number)
	local v5 = {}
	TowerStatResolver.mergeStats(v5, p.Defaults)

	if p2 < 1 then
		return v5
	end

	local v6 = nil

	for i = 1, p2 do
		local upgrade = p.Upgrades[i]

		if not upgrade then
			break
		end

		TowerStatResolver.mergeStats(v5, upgrade.Stats)
		v6 = upgrade
	end

	return v5, tbl.deepClone(v6)
end

local function getUpgradeChanges(stats, stats2)
	local v5 = deepCompare(stats, stats2)
	local extras = stats2.Extras
	local upgradeChanges = {}

	if v5.Detections then
		for k, detection in pairs(v5.Detections) do
			local v6 = v3[k]

			if not v6 then
				continue
			end

			local icon = Icons[v6.Icon]

			if icon and detection == true then
				tbl.insert(upgradeChanges, { Icon = icon, Text = v6.Text })
			end
		end
	end

	for k, v6 in pairs(v5) do
		local typeName = type(v6)

		if not (typeName ~= "table" and typeName ~= "boolean") then
			continue
		end

		local icon = Icons[k]

		if not icon then
			continue
		end

		local text

		if stats[k] then
			text = string.format("%s -> %s", stats[k], v6)
		else
			text = string.format("%s", v6)
		end

		tbl.insert(upgradeChanges, { Icon = icon, Text = text })
	end

	if extras then
		for _, extra in ipairs(extras) do
			tbl.insert(upgradeChanges, { Text = extra })
		end
	end

	return upgradeChanges
end

local flag = false

local function assignProps(props)
	local owns = props.Owns or not props.OwnerName
	local visible = props.Visible == nil or props.Visible
	local onAbility = owns and props.OnAbility or function() end
	local onUpgrade = owns and props.OnUpgrade or function() end
	local onSell = owns and props.OnSell or function() end

	local buffs = props.Buffs or {}
	local level = props.Level or 0
	local tower = props.Tower or "Commander"
	local golden = props.Golden or false
	local damage = props.Damage or 1000
	local spent = props.Spent or 2000
	local ammo = props.Ammo or 0
	local maxAmmo = props.MaxAmmo or 0
	local model = props.Model
	local name = model and model.Name
	local locked = props.Locked
	local path = props.Path

	local v5 = useRef(false)
	local v6 = useRef(tower)

	if v6.current ~= tower then
		v5.current = false
		v6.current = tower
	end

	local current = v5.current

	if visible then
		v5.current = true
	end

	local state2 = props.Target
	local setState = props.OnTarget

	if not state2 then
		state2, setState = useState(Enum2.TargetingMode.First)
	end

	local v7 = assert(Troops(tower), "Tower " .. tower .. " does not exist")
	local towerDisplayName = props.TowerDisplayName or v7.Properties.DisplayName or tower
	local v8

	if golden then
		v8 = assert(v7.Stats.Golden, "Tower " .. tower .. " does not have golden stats")
	else
		v8 = v7.Stats.Default
	end

	local level2 = math.clamp(level, 0, #v8.Upgrades)

	local stats = getStats(v8, level2)
	local stats2, v9 = getStats(v8, level2 + 1)

	applyBuffs(buffs, stats)
	applyBuffs(buffs, stats2)
	applyBuffs(buffs, v9)
	local statChanges

	if level2 + 1 > #v8.Upgrades then
		local stats3 = getStats(v8, level2 - 1)
		applyBuffs(buffs, stats3)

		statChanges = getUpgradeChanges(stats3, stats)
	else
		statChanges = getUpgradeChanges(stats, stats2)
	end

	local merged = tbl.merge({}, v9, { Stats = stats2 })

	local detections = stats.Detections or {}
	local detections2 = {}
	local abilities = {}

	for k, detection in pairs(detections) do
		local v10 = v3[k]

		if not v10 then
			continue
		end

		local icon = Icons[v10.Icon]

		if icon and detection then
			tbl.insert(detections2, { Icon = icon })
		end
	end

	for _, v10 in ipairs(v8.Defaults.Abilities or {}) do
		if TowerUpgradeUtils.matchesPath(v10, path) then
			tbl.insert(abilities, tbl.merge({}, v10, {
				Icon = TowerAbilityIcons.getIcon(v7, name, v10)
			}))
		end
	end

	local function updateTarget(flag2: boolean) -- 2 equivalent calls inferred from this helper
		return function()
			if not owns then
				v.Create({
					Text = "You can only re-target your towers!",
					Color = Color3.fromRGB(255, 0, 0)
				})

				return
			end

			local v10 = (getTargetIndex(state2) or 1) + (flag2 and 1 or -1) -- inferred equivalent call
			setState(frozen[#frozen < v10 and 1 or v10 < 1 and #frozen or v10])
		end
	end

	local function checkUpgrade(...)
		if flag then
			return
		end

		flag = true

		task.delay(0.1, function()
			flag = false
		end)

		if level2 >= #v8.Upgrades then
			v.Create({
				Text = "Your tower is already max level!",
				Color = Color3.fromRGB(255, 0, 0)
			})
		else
			return onUpgrade(...)
		end
	end

	local function fn(...)
		if flag then
			return
		end

		flag = true

		task.delay(0.1, function()
			flag = false
		end)

		onSell(...)
	end

	if not owns then
		local text = "You can only sell your tower!"
		fn = function()
			v.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })
		end
	end

	local v10 = {}
	v10.OnSell = fn
	v10.OwnerName = props.OwnerName
	v10.Owns = owns
	v10.Locked = locked
	v10.Animatable = current
	v10.UpdateTargetLeft = updateTarget(true) -- inferred equivalent call
	v10.UpdateTargetRight = updateTarget(false) -- inferred equivalent call
	v10.TargetName = v2[state2] or v2[1]
	v10.Detections = detections2

	if not owns then
		local text = "You can only use your own towers abilities!"
		onAbility = function()
			v.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })
		end
	end

	v10.OnAbility = onAbility

	if not owns then
		local text = "You can only upgrade your tower!"
		checkUpgrade = function()
			v.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })
		end
	end

	v10.OnUpgrade = checkUpgrade
	v10.SellPrice = math.floor(getCurrentPrice(level2, v8) / 3) -- inferred equivalent call
	v10.MaxUpgrades = #v8.Upgrades
	v10.Visible = visible
	v10.Level = level2
	v10.Tower = tower
	v10.TowerDisplayName = towerDisplayName
	v10.Golden = golden
	v10.Damage = damage
	v10.Spent = spent
	v10.Ammo = ammo
	v10.MaxAmmo = maxAmmo
	v10.Stats = stats
	v10.StatChanges = statChanges
	v10.NextUpgrade = merged
	v10.Buffs = buffs
	v10.Model = model
	v10.Units = props.Units or {}
	v10.Options = props.Options or {}
	v10.Path = props.Path
	v10.OnOption = props.OnOption
	v10.Abilities = abilities
	v10.TowerIconOverride = v4[tower]
	v10.Cooldown = props.Cooldown
	local globalOptionsCoolDown

	if props.GlobalOptionsCoolDown and props.GlobalOptionsCoolDown > 0 then
		globalOptionsCoolDown = props.GlobalOptionsCoolDown
	end

	v10.GlobalOptionsCoolDown = globalOptionsCoolDown

	v10.GlobalOptionsSync = props.GlobalOptionsSync or nil
	v10.GlobalOptionsStart = props.GlobalOptionsStart or nil
	return v10
end

return function(props, ...)
	local v5 = useCharmSelector(SettingsStore.getState, function(p)
		return p.Game and p.Game["Prefer Vertical Upgrades"]
	end)

	useGameRule("UpgradeCostMultiplier", 1)
	useGameRule("TowerRangeMultiplier", 1)

	local v6 = props.Alignment
	local v7 = useMediaQuery("large")

	if not v6 then
		v6 = "Horizontal"

		if v5 or not v7 then
			local VRService = game:GetService("VRService")
			v6 = not VRService.VREnabled and "Vertical" or v6
		end
	end

	local v8 = alignments[v6]

	assert(v8, "Invalid alignment: " .. v6)

	local mobile = nil
	local v9 = useScale(2, nil, true)
	local v10 = assignProps(props)

	if props.Visible == false then
		return
	end

	if props.Model ~= nil and props.Visible == false then
		mobile = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = "Double Tap to Place",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextStrokeTransparency = 0.8,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -95 * v9),
			Size = UDim2.new(0.5, 0, 0, 20),
			Visible = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		})
	end

	return React.createElement(React.Fragment, {}, {
		upgrades = createElement(v8, v10, ...),
		mobile = mobile
	})
end