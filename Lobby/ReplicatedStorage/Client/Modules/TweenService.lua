local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local isClient = RunService:IsClient()

local function tryRequire(p) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(require, p)
	return if success then result else nil
end

local v = {
	CFrame = true,
	Vector3 = true,
	Vector2 = true,
	UDim2 = true,
	Color3 = true
}

local function lerpValue(data, data2, p: number)
	local typeName = typeof(data)

	if typeName == "boolean" or typeName == "EnumItem" then
		return data2
	end

	if typeName == "number" then
		return (math.lerp(data, data2, p))
	end

	if v[typeName] then
		return data:Lerp(data2, p)
	end

	if typeName == "Rect" then
		return Rect.new(data.Min:Lerp(data2.Min, p), data.Max:Lerp(data2.Max, p))
	elseif typeName == "UDim" then
		return UDim.new(math.lerp(data.Scale, data2.Scale, p), (math.lerp(data.Offset, data2.Offset, p)))
	elseif typeName == "Vector2int16" then
		return Vector2int16.new(math.lerp(data.X, data2.X, p), (math.lerp(data.Y, data2.Y, p)))
	end

	error(`lerpValue: Unsupported type {typeName}`)
end

local function getPropertyValue(model, k: string) -- 2 equivalent calls inferred from this helper
	if not model:IsA("Model") then
		return model[k]
	end

	if k == "CFrame" then
		return model:GetPivot()
	elseif k == "Position" then
		return model:GetPivot().Position
	elseif k == "Scale" then
		return model:GetScale()
	end

	return model[k]
end

local v2 = {}
local v3 = {}
local v4 = {}

local v5 = {}

local function queuePartMove(p, cframe: CFrame) -- 2 equivalent calls inferred from this helper
	v5[p] = cframe
end

local function flushPartMoves()
	local count = 0

	for _ in v5 do
		count += 1
	end

	if count == 0 then
		return
	end

	local v6 = table.create(count)
	local v7 = table.create(count)
	local v8 = 1

	for k, v9 in v5 do
		v6[v8] = k
		v7[v8] = v9
		v8 += 1
	end

	pcall(function()
		Workspace:BulkMoveTo(v6, v7)
	end)

	for k in v5 do
		v5[k] = nil
	end
end

Scheduler.add("TweenHeartbeat", RunService.Heartbeat, function(p: number)
	for k in v2 do
		k(p)
	end

	if RunService:IsServer() then
		flushPartMoves()
	end
end)

Scheduler.add("TweenStepped", RunService.Stepped, function(_, p: number)
	for k in v3 do
		k(p)
	end
end)

if RunService:IsClient() then
	Scheduler.add("TweenRenderStepped", RunService.RenderStepped, function(p: number)
		for k in v4 do
			k(p)
		end

		flushPartMoves()
	end)
end

local function connectToEvent(event, fn)
	if event == Enum2.TweenPriority.Heartbeat then
		v2[fn] = true
		return function()
			v2[fn] = nil
		end
	end

	if event == Enum2.TweenPriority.Stepped then
		v3[fn] = true
		return function()
			v3[fn] = nil
		end
	end

	if event ~= Enum2.TweenPriority.RenderStepped then
		error(`TweenService: TweenPriority "{event}" is not supported`)
	elseif RunService:IsServer() then
		error("TweenService: TweenPriority.RenderStepped is not supported on the server")
	else
		v4[fn] = true
		return function()
			v4[fn] = nil
		end
	end
end

local class = {}
class.__index = class

local object = setmetatable({}, { __mode = "k" })

function class:new(tweenInfo, updateCallback)
	local set = {}

	local fn
	local v6 = nil

	if type(updateCallback) == "table" then
		local clone = table.clone(updateCallback)

		local v7 = {}

		for k, v8 in clone do
			local propertyValue = getPropertyValue(self, k) -- inferred equivalent call
			assert(typeof(propertyValue) == typeof(v8), "Initial and final values must be of the same type")

			set[k] = true
		end

		fn = function()
			for k in clone do
				set[k] = true
				v7[k] = getPropertyValue(self, k) -- inferred equivalent call
			end

			if clone.Position and not clone.CFrame then
				if self:IsA("BasePart") then
					v6 = self.CFrame
				elseif self:IsA("Model") then
					v6 = self:GetPivot()
				end
			end
		end

		updateCallback = function(p: number)
			for k, v8 in clone do
				if not set[k] then
					continue
				end

				local v9 = lerpValue(v7[k], v8, p)

				if self:IsA("BasePart") then
					local instance = self

					if k == "CFrame" then
						queuePartMove(instance, v9) -- inferred equivalent call
						continue
					end

					if k == "Position" and v6 then
						local v10 = v6 - v6.Position
						queuePartMove(instance, CFrame.new(v9) * v10) -- inferred equivalent call
						continue
					end
				end

				if self:IsA("Model") then
					if k == "CFrame" then
						self:PivotTo(v9)
						continue
					end

					if k == "Position" then
						local v10 = v6 or self:GetPivot()
						local v11 = v10 - v10.Position
						self:PivotTo(CFrame.new(v9) * v11)
						continue
					elseif k == "Scale" then
						self:ScaleTo(v9)
						continue
					end
				end

				self[k] = v9
			end
		end
	end

	return (setmetatable({
		Instance = self,
		TweenInfo = tweenInfo,
		Event = Enum2.TweenPriority.Stepped,
		PlaybackState = Enum.PlaybackState.Begin,
		Completed = Signal.new(),
		_time = 0,
		_onTweenPlay = fn,
		_updateCallback = updateCallback,
		_updateConnection = nil,
		_delayedThread = nil,
		_properties = set
	}, class))
end

function class:Play()
	if not object[self.Instance] then
		object[self.Instance] = {}
	end

	if typeof(self._updateCallback) == "table" then
		for k in self._updateCallback do
			if object[self.Instance][k] then
				object[self.Instance][k]._properties[k] = nil
			end

			object[self.Instance][k] = self
		end
	end

	self:_stop()

	if self.PlaybackState ~= Enum.PlaybackState.Paused then
		self._time = 0
	end

	assert(self.Event)

	self.PlaybackState = self.TweenInfo.DelayTime > 0 and Enum.PlaybackState.Delayed or Enum.PlaybackState.Playing

	local result = tryRequire(ReplicatedStorage.Shared.Modules.GameState) -- inferred equivalent call
	local result2 = tryRequire(ReplicatedStorage.Shared.Modules.TimescaleUtilities) -- inferred equivalent call

	local function delayFunc(delayTime: number, fn) -- 1 equivalent call inferred from this helper
		if result2 and result2.Delay then
			return result2.Delay(delayTime, fn)
		end

		return task.delay(delayTime, fn)
	end

	local function fn()
		self.PlaybackState = Enum.PlaybackState.Playing

		if self._onTweenPlay then
			self._onTweenPlay()
		end

		local easingStyle = self.TweenInfo.EasingStyle
		local easingDirection = self.TweenInfo.EasingDirection
		local repeatCount = self.TweenInfo.RepeatCount
		local reverses = self.TweenInfo.Reverses

		local v6 = (repeatCount + 1) * (reverses and 2 or 1)
		local count = 0

		self._updateConnection = connectToEvent(self.Event, function(p: number)
			local timeScale = result and result.TimeScale or 1

			if isClient and TimeField.hasFields() then
				timeScale *= TimeField.scaleFor(self.Instance)
			end

			self._time += p * timeScale

			local v7 = math.min(self._time / self.TweenInfo.Time - count, 1)
			local value = TweenService:GetValue(v7, easingStyle, easingDirection)

			if reverses and count % 2 == 1 then
				value = 1 - value
			end

			self._updateCallback(value)

			if v7 >= 1 then
				count += 1
			end

			if v6 <= count then
				self:_stop()
				self.PlaybackState = Enum.PlaybackState.Completed
				self.Completed:Fire()
			end
		end)
	end

	self._delayedThread = delayFunc(self.TweenInfo.DelayTime, fn) -- inferred equivalent call
end
function class:_stop()
	if object[self.Instance] then
		for k in self._properties do
			local v6 = object[self.Instance]

			if v6 and v6[k] == self then
				v6[k] = nil
			end
		end
	end

	if self._updateConnection then
		self._updateConnection()
		self._updateConnection = nil
	end

	if self._delayedThread and coroutine.status(self._delayedThread) == "suspended" then
		task.cancel(self._delayedThread)
	end

	self._delayedThread = nil
end

function class:Cancel()
	if self.PlaybackState ~= Enum.PlaybackState.Begin then
		self:_stop()
		self.PlaybackState = Enum.PlaybackState.Cancelled
	end
end

function class:Pause()
	if self.PlaybackState == Enum.PlaybackState.Playing then
		self:_stop()
		self.PlaybackState = Enum.PlaybackState.Paused
	end
end

local TweenService_2 = {}

function TweenService_2:GetValue(p: number, p2, p3)
	return TweenService:GetValue(p, p2, p3)
end

function TweenService_2.Create(_, p, p2, p3)
	return class.new(p, p2, p3)
end

return TweenService_2