local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityAmmoStore)
local ActionPanel = require(script.Parent.ActionPanel)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local UpgradeActionSelector = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradeActionSelector)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local useTowerReplicatorField = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowerReplicatorField)

local createElement = React.createElement
local useMemo = React.useMemo

local v = {}
local v2 = {}

local function isAbilityAmmoIdForUID(value: string, list: string): boolean -- 1 equivalent call inferred from this helper
	local v3 = string.match(value, "%d+$")

	if v3 then
		return v3 == list
	end

	return string.sub(value, -#list) == list
end

local function shallowCompareValues(p, p2)
	if p == p2 then
		return true
	end

	if typeof(p) == "table" and typeof(p2) == "table" then
		return tbl.shallowCompare(p, p2)
	end

	return false
end

local function deepCompareValues(p, p2)
	if p == p2 then
		return true
	end

	if typeof(p) == "table" and typeof(p2) == "table" then
		return tbl.deepCompare(p, p2)
	end

	return false
end

return React.memo(function(props)
	local uid = props.UID
	local v3

	if uid and uid ~= 0 then
		v3 = uid
	end

	local v4 = useCharmSelector(
		UpgradesStore.getState,
		UpgradeActionSelector.select,
		nil,
		UpgradeActionSelector.isEqual
	)

	local abilityAmmoStore = useCharmSelector(AbilityAmmoStore.getState, function(items)
		if not uid or uid == 0 then
			return v
		end

		local v5 = tostring(uid)
		local result = {}

		for k, item in items do
			if isAbilityAmmoIdForUID(k, v5) then -- inferred equivalent call
				result[k] = item
			end
		end

		return result
	end, { uid or false }, deepCompareValues)

	local disabledAbilities = useTowerReplicatorField(v3, "DisabledAbilities", v2, shallowCompareValues) or v2

	local towerActions = useMemo(function()
		if props.BuildTowerActions then
			return props.BuildTowerActions({
				Units = v4.units,
				GlobalOptionsCoolDown = v4.globalOptionsCoolDown,
				GlobalOptionsStart = v4.globalOptionsStart,
				AbilityAmmoStore = abilityAmmoStore,
				DisabledAbilities = disabledAbilities
			})
		end

		return props.TowerActions or {}
	end, { props.BuildTowerActions, props.TowerActions, v4, abilityAmmoStore, disabledAbilities })

	return createElement(ActionPanel, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
		Faded = props.Faded,
		Transparency = props.Transparency,
		TowerName = props.TowerName,
		TowerDisplayName = props.TowerDisplayName,
		TowerActions = towerActions
	})
end, function(data, data2): boolean
	if
		data.Size == data2.Size
		and data.Position == data2.Position
		and data.AnchorPoint == data2.AnchorPoint
		and data.LayoutOrder == data2.LayoutOrder
		and data.Visible == data2.Visible
		and data.Faded == data2.Faded
		and data.Transparency == data2.Transparency
		and data.TowerName == data2.TowerName
		and data.TowerDisplayName == data2.TowerDisplayName
		and data.TowerActions == data2.TowerActions
		and data.BuildTowerActions == data2.BuildTowerActions
	then
		return data.UID == data2.UID
	end

	return false
end)