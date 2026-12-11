local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	level = 0,
	tower = "Scout",
	towerDisplayName = nil,
	golden = false,
	valid = false,
	showBoundaries = false,
	figure8 = false,
	range = 0,
	flightRange = nil,
	extraRings = {},
	boundary = 0,
	deadzone = 0,
	buildzone = 0,
	damage = 0,
	cash = nil,
	spent = 0,
	ammo = 0,
	maxAmmo = 0,
	units = {},
	unitsChanged = -1,
	buffs = {},
	options = {},
	target = Enum2.TargetingMode.First,
	targetModel = nil,
	path = nil,
	enabled = false,
	disabled = false,
	locked = false,
	ownerName = nil,
	model = nil,
	globalOptionsStart = 0,
	globalOptionsCoolDown = 0,
	globalOptionsSync = 0
}

local signal, v2 = Charm.signal(v)
local v3 = 0
local v4 = nil

local UpgradesStore = {
	Target = Signal.new(),
	UpdateOption = Signal.new(),
	Sell = Signal.new(),
	Upgrade = Signal.new()
}

UpgradesStore.getState = signal

local function areValuesEqual(p, p2) -- 3 equivalent calls inferred from this helper
	if p == p2 then
		return true
	end

	if typeof(p) == "table" and typeof(p2) == "table" then
		return tbl.deepCompare(p, p2)
	end

	return false
end

local function areStatesEqual(items, items2): boolean
	for k, item in items do
		if not areValuesEqual(item, items2[k]) then -- inferred equivalent call
			return false
		end
	end

	for k, item in items2 do
		if not areValuesEqual(item, items[k]) then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function publishStateIfChanged(p): boolean -- 25 equivalent calls inferred from this helper
	if areStatesEqual(signal(), p) then
		return false
	end

	v2(p)
	return true
end

local function getWorkingState() -- 49 equivalent calls inferred from this helper
	return v4 or signal()
end

local function setStateIfChanged(p): boolean
	if v3 > 0 then
		if areStatesEqual(getWorkingState(), p) then -- inferred equivalent call
			return false
		end

		v4 = p
	else
		if areStatesEqual(signal(), p) then
			return false
		end

		v2(p)
	end

	return true
end

local function flushPendingState()
	local v5 = v4
	v4 = nil

	if not v5 then
		return false
	end

	return publishStateIfChanged(v5) -- inferred equivalent call
end

function UpgradesStore.batch(callback)
	v3 += 1

	local success, result = pcall(callback)
	v3 -= 1

	if not success then
		if v3 == 0 then
			v4 = nil
		end

		error(result, 2)
	end

	if v3 ~= 0 then
		return result
	end

	local v5 = v4
	v4 = nil

	if not v5 then
		return result
	end

	if areStatesEqual(signal(), v5) then
		return result
	end

	v2(v5)

	return result
end

function UpgradesStore.reset()
	local merged = tbl.merge({}, v, { disabled = getWorkingState().disabled }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.setLocked(locked: boolean)
	local merged = tbl.merge({}, getWorkingState(), { locked = locked }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.setDisabled(disabled: boolean)
	local merged = tbl.merge({}, getWorkingState(), { disabled = disabled }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.setFigure8Enabled(figure: boolean)
	local merged = tbl.merge({}, getWorkingState(), { figure8 = figure }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.addUnit(data)
	local workingState = getWorkingState() -- inferred equivalent call
	local v5 = nil

	for i, unit in ipairs(workingState.units) do
		if unit.id == data.id then
			v5 = i
			break
		end
	end

	local v6 = { id = data.id, icon = data.icon, interval = data.interval, started = data.started }

	local clone = tbl.clone(workingState.units)
	local unitsChanged = workingState.unitsChanged

	if v5 then
		clone[v5] = v6
	else
		unitsChanged += 1
		tbl.insert(clone, v6)
	end

	local merged = tbl.merge({}, workingState, { units = clone, unitsChanged = unitsChanged })

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.removeUnit(p)
	local workingState = getWorkingState() -- inferred equivalent call
	local clone = tbl.clone(workingState.units)
	local flag = false

	for i, v5 in ipairs(clone) do
		if v5.id == p then
			tbl.remove(clone, i)
			flag = true
			break
		end
	end

	if flag then
		local merged = tbl.merge({}, workingState, {
			units = clone,
			unitsChanged = workingState.unitsChanged + 1
		})

		if v3 > 0 then
			if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
				return
			end

			v4 = merged
		else
			publishStateIfChanged(merged) -- inferred equivalent call
		end
	end
end

function UpgradesStore.updateTowerOptions(p)
	local workingState = getWorkingState() -- inferred equivalent call
	local merged = tbl.merge({}, workingState.options)
	local v5 = false

	for k, v6 in merged do
		local selected = p[v6.Name]

		if selected == nil then
			continue
		end

		local merged2 = tbl.merge({}, v6)
		merged2.Selected = selected

		merged[k] = merged2
		v5 = true
	end

	if not v5 then
		return
	end

	local merged2 = tbl.merge({}, workingState, { options = merged })

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged2) then -- inferred equivalent call
			return
		end

		v4 = merged2
	else
		publishStateIfChanged(merged2) -- inferred equivalent call
	end
end

function UpgradesStore.updateGlobalOptions(globalOptionsCoolDown: number)
	local merged = tbl.merge({}, getWorkingState(), { -- inferred equivalent call
		globalOptionsCoolDown = globalOptionsCoolDown
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateGlobalOptionsStart(globalOptionsStart: number)
	local merged = tbl.merge({}, getWorkingState(), { globalOptionsStart = globalOptionsStart }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateGlobalOptionsSync(globalOptionsSync: number)
	local merged = tbl.merge({}, getWorkingState(), { globalOptionsSync = globalOptionsSync }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateTower(data)
	local workingState = getWorkingState() -- inferred equivalent call
	local v5

	if data.model then
		local v6 = data.model:GetExtentsSize() / 2
		v5 = math.max(v6.X, v6.Z) + 0.2
	else
		v5 = 0
	end

	local merged = tbl.merge({}, v, {
		level = data.level,
		tower = data.tower,
		towerDisplayName = data.towerDisplayName or data.tower,
		valid = data.valid,
		path = data.path or workingState.path,
		golden = data.golden or false,
		flightRange = data.flightRange or nil,
		extraRings = data.extraRings or {},
		showBoundaries = data.showBoundaries or false,
		figure8 = data.figure8 or false,
		range = data.range or 0,
		boundary = data.boundary or v5,
		deadzone = data.deadzone or 0,
		buildzone = data.buildzone or 0,
		damage = data.damage or 0,
		cash = data.cash,
		spent = data.spent or 0,
		ammo = data.ammo or 0,
		maxAmmo = data.maxAmmo or 0,
		units = data.units or {},
		unitsChanged = data.unitsChanged or -1,
		buffs = data.buffs or {},
		options = data.options or {},
		targetModel = data.targetModel or nil,
		ownerName = data.ownerName,
		target = data.target or Enum2.TargetingMode.First,
		enabled = data.enabled,
		model = data.model,
		disabled = workingState.disabled,
		locked = data.locked or false,
		globalOptionsCoolDown = data.globalOptionsCoolDown,
		globalOptionsStart = data.globalOptionsStart,
		globalOptionsSync = data.globalOptionsSync
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateBuff(p: string, p2)
	local workingState = getWorkingState() -- inferred equivalent call
	local merged = tbl.merge({}, workingState.buffs)
	merged[p] = p2

	local merged2 = tbl.merge({}, workingState, { buffs = merged })

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged2) then -- inferred equivalent call
			return
		end

		v4 = merged2
	else
		publishStateIfChanged(merged2) -- inferred equivalent call
	end
end

function UpgradesStore.updateLevel(p: number?)
	local workingState = getWorkingState() -- inferred equivalent call
	local merged = tbl.merge({}, workingState, {
		level = p or workingState.level or 0
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateValid(p, valid: boolean)
	local workingState = getWorkingState() -- inferred equivalent call

	if p ~= workingState.model then
		return
	end

	local merged = tbl.merge({}, workingState, { valid = valid })

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateVisibility(enabled: boolean)
	local merged = tbl.merge({}, getWorkingState(), { enabled = enabled }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateZone(data)
	local workingState = getWorkingState() -- inferred equivalent call
	local merge = tbl.merge
	local v5 = {
		range = data.range or workingState.range,
		boundary = data.boundary or workingState.boundary,
		deadzone = data.deadzone or workingState.deadzone,
		buildzone = data.buildzone or workingState.buildzone,
		flightRange = data.flightRange or workingState.flightRange,
		extraRings = 0
	}
	local extraRings

	if data.extraRings == nil then
		extraRings = workingState.extraRings
	else
		extraRings = data.extraRings
	end

	v5.extraRings = extraRings
	local merged = merge({}, workingState, v5)

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateStats(data)
	local workingState = getWorkingState() -- inferred equivalent call
	local merged = tbl.merge({}, workingState, {
		spent = data.spent or workingState.spent,
		damage = data.damage or workingState.damage,
		cash = data.cash or workingState.cash,
		ammo = data.ammo or workingState.ammo,
		maxAmmo = data.maxAmmo or workingState.maxAmmo
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateTargettedEnemy(p)
	local merged = tbl.merge({}, getWorkingState(), { -- inferred equivalent call
		targetModel = p or nil
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateOwner(ownerName: string?)
	local merged = tbl.merge({}, getWorkingState(), { ownerName = ownerName }) -- inferred equivalent call

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateTowerDisplayName(p: string?)
	local workingState = getWorkingState() -- inferred equivalent call
	local merged = tbl.merge({}, workingState, {
		towerDisplayName = p or workingState.tower
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateUnits(p)
	local workingState = getWorkingState() -- inferred equivalent call
	local units = p or workingState.units

	if areValuesEqual(workingState.units, units) then -- inferred equivalent call
		return
	end

	local merged = tbl.merge({}, workingState, {
		units = units,
		unitsChanged = workingState.unitsChanged + 1
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateTarget(p)
	local merged = tbl.merge({}, getWorkingState(), { -- inferred equivalent call
		target = p or Enum2.TargetingMode.First
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updateFlightRange(p: number?)
	local merged = tbl.merge({}, getWorkingState(), { -- inferred equivalent call
		flightRange = p or nil
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

function UpgradesStore.updatePath(p)
	local merged = tbl.merge({}, getWorkingState(), { -- inferred equivalent call
		path = p or nil
	})

	if v3 > 0 then
		if areStatesEqual(getWorkingState(), merged) then -- inferred equivalent call
			return
		end

		v4 = merged
	else
		publishStateIfChanged(merged) -- inferred equivalent call
	end
end

return UpgradesStore