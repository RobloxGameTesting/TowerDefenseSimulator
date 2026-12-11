local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Timeline = {}
Timeline.__index = Timeline

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Promise = require(script.Parent.Promise)
require(ReplicatedStorage.Shared.Types.PromiseTypes)

function Timeline.new(options, flag: boolean?)
	local self = setmetatable({}, Timeline)

	self._events = options or {}
	self._currentEvent = 0
	self._currentEventTime = 0
	self._waitForFunctionFinish = flag or true
	self._waitingForFunction = false

	return self
end

function Timeline:AddEvent(time: number, event)
	table.insert(self._events, { time = time, event = event })
end

function Timeline:Update(p: number): boolean
	self._currentEventTime += p * GameState.TimeScale

	while self._currentEvent < #self._events and self._currentEventTime >= self._events[self._currentEvent + 1].time do
		self._currentEvent += 1
		self._waitingForFunction = true
		self._events[self._currentEvent].event()
		self._waitingForFunction = false
	end

	return self._currentEvent >= #self._events
end

function Timeline:Reset()
	self._currentEvent = 0
	self._currentEventTime = 0
end

function Timeline:Stop()
	if self._runningPromise then
		self._runningPromise:cancel()
		self._runningPromise = nil
	end
end

function Timeline:Play()
	self:Stop()
	self:Reset()

	local runningPromise = Promise.new(function(callback, _, callback2)
		local heartbeatConnection = nil

		local function finish() -- 2 equivalent calls inferred from this helper
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end

			callback()
		end

		callback2(function()
			finish() -- inferred equivalent call
		end)

		local RunService = game:GetService("RunService")
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			if self._waitForFunctionFinish and self._waitingForFunction then
				return
			end

			if self:Update(dt * (GameState.TimeScale or 1)) then
				finish() -- inferred equivalent call
			end
		end)
	end)

	self._runningPromise = runningPromise
	return runningPromise
end

return Timeline