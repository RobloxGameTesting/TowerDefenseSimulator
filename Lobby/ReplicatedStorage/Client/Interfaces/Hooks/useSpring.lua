local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SpringValue = require(ReplicatedStorage.Client.Interfaces.Hooks.Utility.SpringValue)

local useMemo = React.useMemo
local useEffect = React.useEffect

local v = {}

Scheduler.add("UpdateSprings", RunService.RenderStepped, function(p: number)
	debug.profilebegin("updateReactSpring")

	for k, v2 in pairs(v) do
		if not v2.updateState then
			continue
		end

		debug.profilebegin("springUpdate")
		local v3 = k:Update(p)
		v2.updateState(k:GetValue())
		debug.profileend()

		if not v3 then
			v[k] = nil
		end
	end

	debug.profileend()
end)

local function createSpring(updateState, p: number, p2: number?, p3: number?)
	local v2 = SpringValue.new(p, p3, p2)
	local typeName = typeof(p)

	rawset(v2, "isNumber", typeName == "number")
	rawset(v2, "lastUpdated", tick())

	local v3 = {}
	v3.updateState = updateState

	function v3.setSpeed(p4: number)
		v2:SetSpeed(p4)
	end

	function v3.setTarget(p4)
		assert(typeof(p4) == typeName, "Spring 'Target' must be of the same type as the base value")

		if p4 == v2:GetGoal() then
			return
		end

		v2:SetGoal(p4)
		v[v2] = v3
	end

	function v3.setValue(p4)
		assert(typeof(p4) == typeName, "Spring 'Value' must be of the same type as the base value")

		if p4 == v2:GetValue() then
			return
		end

		v2:SetValue(p4)
		v[v2] = v3
	end

	function v3.impulse(p4)
		assert(typeof(p4) == typeName, "Spring 'Impulse' must be of the same type as the base value")

		v2:Impulse(p4)
		v[v2] = v3
	end

	return v3, v2
end

return function(p, value: number?, value2: number?, flag: boolean?)
	local typeName = typeof(p)
	local v2 = typeName == "number"
	local v3 = nil
	local updateState = nil

	if flag then
		v3, updateState = React.useBinding(p)
	else
		assert(false, "useSpring must be used with a binding")
	end

	local v4, v5 = useMemo(function()
		assert(
			v2 or typeName == "Vector2" or typeName == "Vector3" or typeName == "UDim" or typeName == "UDim2" or typeName == "Color3",
			"Spring base value must be a number | Vector2 | Vector3 | UDim | UDim2 | Color3"
		)

		return createSpring(updateState, p, value or 1, value2 or 1)
	end, {})

	useEffect(function()
		return function()
			v[v5] = nil
		end
	end, {})

	v4.updateState = updateState

	return v3, v4.setTarget, v4.setValue, v4.impulse, v4.setSpeed
end