local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UnitReplicator = require(ReplicatedStorage.Client.Modules.Replicators.UnitReplicator)

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local v = { PathDistance = true, ForcePosition = true, TotalDamage = true }

local function createState()
	return {
		units = {},
		_lookup = {},
		_tower = nil,
		_unitAdded = nil,
		_unitRemoved = nil
	}
end

local function cleanupState(state)
	if state._unitAdded then
		state._unitAdded:Disconnect()
	end

	if state._unitRemoved then
		state._unitRemoved:Disconnect()
	end

	for _, unit in ipairs(state.units) do
		if unit._changed then
			unit._changed:Disconnect()
		end
	end

	state.units = {}
	state._lookup = {}
	state._tower = nil
	state._unitAdded = nil
	state._unitRemoved = nil
end

local function publishUnits(p, callback) -- 6 equivalent calls inferred from this helper
	callback(table.clone(p.units))
end

local function updateUnit(p, callback, p2, p3: string, p4)
	if not p._lookup[p2] then
		return
	end

	for _, unit in ipairs(p.units) do
		if unit.value == p2 then
			unit.states = table.clone(unit.states)
			unit.states[p3] = p4
			break
		end
	end

	publishUnits(p, callback) -- inferred equivalent call
end

local function addUnit(p, callback, child)
	if p._lookup[child] then
		return
	end

	local v2 = child.Value and UnitReplicator.GetNPCFromFolder(child.Value)

	if not v2 then
		return
	end

	if not v2.Model.PrimaryPart then
		v2.Model:GetPropertyChangedSignal("Primary"):Wait()
	end

	if not v2.Model.PrimaryPart:FindFirstChild("Node") then
		return
	end

	local v3 = {
		model = v2.Model,
		value = child,
		states = v2.Replicator:GetAllStates(),
		_changed = v2.Replicator.Changed:Connect(function(p2: string, p3)
			if v[p2] then
				return
			end

			updateUnit(p, callback, child, p2, p3)
		end)
	}

	p._lookup[child] = true
	table.insert(p.units, v3)
	publishUnits(p, callback) -- inferred equivalent call
end

local function removeUnit(p, callback, child)
	if not p._lookup[child] then
		return
	end

	for i, unit in ipairs(p.units) do
		if unit.value == child then
			if unit._changed then
				unit._changed:Disconnect()
			end

			p._lookup[child] = nil
			table.remove(p.units, i)
			publishUnits(p, callback) -- inferred equivalent call
			break
		end
	end
end

local function setTower(current, setState, tower)
	cleanupState(current)

	if not tower then
		publishUnits(current, setState) -- inferred equivalent call
		return
	end

	current._tower = tower

	local units = tower:FindFirstChild("Units")

	if not units then
		publishUnits(current, setState) -- inferred equivalent call
		return
	end

	task.defer(function()
		for _, child in ipairs(units:GetChildren()) do
			addUnit(current, setState, child)
		end
	end)

	current._unitAdded = units.ChildAdded:Connect(function(child)
		addUnit(current, setState, child)
	end)

	current._unitRemoved = units.ChildRemoved:Connect(function(child)
		removeUnit(current, setState, child)
	end)
	publishUnits(current, setState) -- inferred equivalent call
end

local function useUnits(tower)
	local state, setState = useState({})
	local v2 = useRef(nil)

	useEffect(function()
		local current = v2.current

		if not current then
			current = createState()
			v2.current = current
		end

		return function()
			cleanupState(current)
		end
	end, {})

	useEffect(function()
		local current = v2.current

		if current then
			setTower(current, setState, tower)
		end
	end, { tower, v2 })

	return state
end

return useUnits