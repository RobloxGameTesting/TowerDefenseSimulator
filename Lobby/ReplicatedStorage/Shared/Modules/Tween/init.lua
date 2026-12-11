local RunService = game:GetService("RunService")
local Easing = require(script:WaitForChild("Easing"))

local newRect = Rect.new
local newUDim = UDim.new
local newRegion3 = Region3.new
local newVector3 = Vector3.new
local newNumberRange = NumberRange.new
local newColorSequence = ColorSequence.new
local newNumberSequence = NumberSequence.new
local newPhysicalProperties = PhysicalProperties.new
local newNumberSequenceKeypoint = NumberSequenceKeypoint.new

local function Lerp(p, p2, p3) -- 15 equivalent calls inferred from this helper
	return p + p3 * (p2 - p)
end

local lerp = Color3.new().Lerp

local function sortByTime(p, p2): boolean
	return p.Time < p2.Time
end

local insert = table.insert
local sort = table.sort

local v = {
	number = Lerp,
	Color3 = lerp,
	UDim2 = UDim2.new().Lerp,
	CFrame = CFrame.new().Lerp,
	Vector2 = Vector2.new().Lerp,
	Vector3 = newVector3().Lerp,
	UDim = function(p, p2, p3)
		return newUDim(Lerp(p.Scale, p2.Scale, p3), Lerp(p.Offset, p2.Offset, p3)) -- inferred equivalent call
	end,
	Rect = function(p, p2, p3)
		return newRect(
			Lerp(p.Min.X, p2.Min.X, p3), -- inferred equivalent call
			Lerp(p.Min.Y, p2.Min.Y, p3), -- inferred equivalent call
			Lerp(p.Max.X, p2.Max.X, p3), -- inferred equivalent call
			Lerp(p.Max.Y, p2.Max.Y, p3) -- inferred equivalent call
		)
	end,
	PhysicalProperties = function(data, data2, p)
		return newPhysicalProperties(
			Lerp(data.Density, data2.Density, p), -- inferred equivalent call
			Lerp(data.Friction, data2.Friction, p), -- inferred equivalent call
			Lerp(data.Elasticity, data2.Elasticity, p), -- inferred equivalent call
			Lerp(data.FrictionWeight, data2.FrictionWeight, p), -- inferred equivalent call
			Lerp(data.ElasticityWeight, data2.ElasticityWeight, p) -- inferred equivalent call
		)
	end,
	NumberRange = function(p, p2, p3)
		return newNumberRange(Lerp(p.Min, p2.Min, p3), Lerp(p.Max, p2.Max, p3)) -- inferred equivalent call
	end,
	ColorSequence = function(list, list2, p)
		return newColorSequence(lerp(list[1], list2[1], p), lerp(list[2], list2[2], p))
	end,
	Region3 = function(instance, instance2, p)
		local lerp2 = Lerp(instance.CFrame * (-instance.Size * 0.5), instance2.CFrame * (-instance2.Size * 0.5), p) -- inferred equivalent call

		local lerp3 = Lerp(instance.CFrame * (instance.Size * 0.5), instance2.CFrame * (instance2.Size * 0.5), p) -- inferred equivalent call

		local x = lerp2.x
		local v = lerp3.x
		local y = lerp2.y
		local v2 = lerp3.y
		local z = lerp2.z
		local v3 = lerp3.z

		local vector3 = newVector3(x < v and x or v, y < v2 and y or v2, z < v3 and z or v3)

		v = v < x and x or v
		v2 = v2 < y and y or v2
		v3 = v3 < z and z or v3
		return newRegion3(vector3, (newVector3(v, v2, v3)))
	end,
	NumberSequence = function(sequence, sequence2, p)
		local numberSequenceKeypoints = {}
		local timeSet = {}

		for _, keypoint in next, sequence.Keypoints do
			local v = nil
			local v2 = nil

			for _, keypoint2 in next, sequence2.Keypoints do
				if keypoint2.Time == keypoint.Time then
					v = keypoint2
					v2 = v
					break
				elseif keypoint2.Time < keypoint.Time and (v == nil or keypoint2.Time > v.Time) then
					v = keypoint2
				elseif keypoint2.Time > keypoint.Time and (v2 == nil or keypoint2.Time < v2.Time) then
					v2 = keypoint2
				end
			end

			local v3, v4

			if v2 == v then
				v3 = v2.Value
				v4 = v2.Envelope
			else
				local v5 = (keypoint.Time - v.Time) / (v2.Time - v.Time)
				v3 = (v2.Value - v.Value) * v5 + v.Value
				v4 = (v2.Envelope - v.Envelope) * v5 + v.Envelope
			end

			local v5 = (v3 - keypoint.Value) * p + keypoint.Value
			local v6 = (v4 - keypoint.Envelope) * p + keypoint.Envelope
			insert(numberSequenceKeypoints, (newNumberSequenceKeypoint(keypoint.Time, v5, v6)))

			timeSet[keypoint.Time] = true
		end

		for _, keypoint in next, sequence2.Keypoints do
			if timeSet[keypoint.Time] then
				continue
			end

			local v = nil
			local v2 = nil

			for _, keypoint2 in next, sequence.Keypoints do
				if keypoint2.Time == keypoint.Time then
					v = keypoint2
					v2 = v
					break
				elseif keypoint2.Time < keypoint.Time and (v == nil or keypoint2.Time > v.Time) then
					v = keypoint2
				elseif keypoint2.Time > keypoint.Time and (v2 == nil or keypoint2.Time < v2.Time) then
					v2 = keypoint2
				end
			end

			local v3, v4

			if v2 == v then
				v3 = v2.Value
				v4 = v2.Envelope
			else
				local v5 = (keypoint.Time - v.Time) / (v2.Time - v.Time)
				v3 = (v2.Value - v.Value) * v5 + v.Value
				v4 = (v2.Envelope - v.Envelope) * v5 + v.Envelope
			end

			local v5 = (keypoint.Value - v3) * p + v3
			local v6 = (keypoint.Envelope - v4) * p + v4
			insert(numberSequenceKeypoints, (newNumberSequenceKeypoint(keypoint.Time, v5, v6)))
		end

		sort(numberSequenceKeypoints, sortByTime)

		return newNumberSequence(numberSequenceKeypoints)
	end
}

local Heartbeat = RunService.Heartbeat

local Completed = Enum.TweenStatus.Completed
local Canceled = Enum.TweenStatus.Canceled

local function StopTween(state, p) -- 4 equivalent calls inferred from this helper
	if state.Running then
		state.Connection:Disconnect()
		state.Running = false
		local objectTable = state.ObjectTable

		if objectTable then
			objectTable[state.Property] = nil
		end
	end

	local callback = state.Callback

	if callback then
		callback(p and Completed or Canceled)
	end

	return state
end

local function ResumeTween(state)
	if state.Running then
		return
	end

	state.Connection = Heartbeat:Connect(state.Interpolator)
	state.Running = true
	local objectTable = state.ObjectTable

	if objectTable then
		objectTable[state.Property] = state
	end

	return state
end

local function RestartTween(object)
	return ResumeTween(object:ResetElapsedTime())
end

local function WaitTween(p)
	while p.Running and Heartbeat:Wait() do

	end

	return p
end

local v2 = {
	Running = false,
	Wait = WaitTween,
	Stop = StopTween,
	Resume = ResumeTween,
	Restart = RestartTween
}

v2.__index = v2

local openTweens = {}
local v3 = { OpenTweens = openTweens, EasingFunctions = Easing }

function v3.__call(_, p, property, p2, callback, value, value2, p3, callback2, p4)
	local v4 = value2 or 1

	local typeName = typeof(callback)

	if typeof(value) == "EnumItem" then
		value = value.Name
	end

	if typeName == "EnumItem" then
		callback = callback.Name
	end

	if typeName ~= "function" then
		local v5

		if callback then
			v5 = callback .. value or value
		else
			v5 = value
		end

		callback = Easing[v5] or Easing[value]
	end

	if type(value) == "number" then
		p4 = callback2
		callback2 = p3
		p3 = v4
		v4 = value
	end

	local v5 = p[property]
	local v6 = v[p4 or typeof(p2)]
	local total = 0
	local object = setmetatable({ Callback = callback2, Property = property }, v2)
	local objectTable = openTweens[p]

	if objectTable then
		local v7 = objectTable[property]

		if v7 then
			if p3 then
				StopTween(v7, false) -- inferred equivalent call
			else
				return StopTween(object, false) -- inferred equivalent call
			end
		end
	else
		objectTable = {}
		openTweens[p] = objectTable
	end

	function object:ResetElapsedTime()
		total = 0
		return self
	end

	function object.Interpolator(p5)
		total += p5

		if total < v4 then
			p[property] = v6(v5, p2, callback(total, 0, 1, v4))
			return
		end

		StopTween(object, true) -- inferred equivalent call
		p[property] = p2
	end

	objectTable[property] = object
	object.ObjectTable = objectTable

	return ResumeTween(object)
end

function v3.new(value, value2, callback)
	local v4 = value or 1

	if type(value2) == "string" then
		value2 = Easing[value2]
	end

	local total = 0
	local object = setmetatable({}, v2)

	function object:ResetElapsedTime()
		total = 0
		return self
	end

	function object.Interpolator(p)
		total += p

		if total < v4 then
			callback(value2(total, 0, 1, v4))
			return
		end

		callback(1)
		StopTween(object, false) -- inferred equivalent call
	end

	return ResumeTween(object)
end

return (setmetatable(v3, v3))