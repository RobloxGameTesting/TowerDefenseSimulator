local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TimedQueue = {}
TimedQueue.__index = TimedQueue

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local TimeDilation = require(ReplicatedStorage.Shared.Modules.TimeDilation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = {}

function TimedQueue.new(callback, value: number?, value2: number?, flag: boolean?, owner)
	local object = setmetatable({}, TimedQueue)

	object._callback = callback or function() end
	object._time = value or 1

	object._modifier = flag == true
	object._owner = owner

	object._limit = value2 or 1e999
	object._curr = 0

	object._lastSync = 0
	object._rate = 1

	object._timeStarted = ServerTicks.getTime()
	object._tick = 0
	object._maid = Maid.new()

	object.onFire = Signal.new()
	object.onTimeChanged = Signal.new()
	object.onTimeStartedChanged = Signal.new()
	object.onSync = Signal.new()

	v[object] = true
	object._maid:Mark(function()
		object._dead = true
		v[object] = nil
	end)

	return object
end

function TimedQueue:HookToReplicator(replicator, value)
	local v2 = string.gsub(value, " ", "_")

	self._replicator = replicator

	replicator:Set(v2, self._timeStarted)
	replicator:Set(v2 .. "_time", TimeDilation.scaleCooldown(self._time, self._rate))

	self._maid:Mark(self.onFire:Connect(function(p)
		replicator:Set(v2, p)
	end))

	self._maid:Mark(self.onTimeChanged:Connect(function(p)
		replicator:Set(v2 .. "_time", TimeDilation.scaleCooldown(p, self._rate))
	end))

	self._maid:Mark(self.onTimeStartedChanged:Connect(function(p)
		replicator:Set(v2, p)
	end))

	self._maid:Mark(function()
		replicator:Remove(v2)
		replicator:Remove(v2 .. "_time")
	end)
end

function TimedQueue:SetRateSource(rateSource)
	self._rateSource = rateSource
	self._rate = self:_sampleRate()
end

function TimedQueue:_sampleRate()
	if not self._rateSource then
		return 1
	end

	local success, result = pcall(self._rateSource)

	if success then
		return (TimeDilation.sanitizeScale(result))
	end

	return 1
end

function TimedQueue:SetLimit(limit: number)
	self._limit = limit
end

function TimedQueue:Decrement()
	self._curr -= 1
end

function TimedQueue:AddTime(p: number)
	self._timeStarted -= p
	self.onTimeStartedChanged:Fire(self._timeStarted)
end

function TimedQueue:SetCallback(callback)
	self._callback = callback
end

function TimedQueue:SetTimeLeftTo(p: number)
	self._timeStarted = ServerTicks.getTime() - p
	self.onTimeStartedChanged:Fire(self._timeStarted)
end

function TimedQueue:GetTime(_: number)
	return ServerTicks.getTime() - self._timeStarted
end

function TimedQueue:SetTime(time: number)
	assert(time and typeof(time) == "number", "Invalid time")

	self._time = time
	self.onTimeChanged:Fire(time)
end

function TimedQueue:Destroy()
	self._maid:Sweep()
end

RunService.Heartbeat:Connect(function(dt)
	if GameState.GameOver or not GameState.GameStarted then
		return
	end

	local time = ServerTicks.getTime()

	for k in pairs(v) do
		if k._dead then
			v[k] = nil
			k:Destroy()
		else
			local rate = k:_sampleRate()
			k._tick += dt * GameState.TimeScale * rate
			k._lastSync += dt

			if rate ~= k._rate then
				k._rate = rate
				k._timeStarted = TimeDilation.queueAnchor(time, k._tick, rate)
				k.onTimeStartedChanged:Fire(k._timeStarted)
				k.onTimeChanged:Fire(k._time)
			end

			local playerInstance = k._owner and k._owner.PlayerInstance
			local v2 = 1

			if playerInstance and GameRules.HasSkill(Enum2.SkillTreeNode.ExpandedBarracks) then
				v2 -= SkillsUtil.skillEval(playerInstance, Enum2.SkillTreeNode.ExpandedBarracks) / 100
			end

			if k._time * v2 <= k._tick and k._curr < k._limit then
				k._tick = 0
				k._curr += 1
				k.onFire:Fire(time)
				k._callback()
			end
		end
	end
end)

return TimedQueue