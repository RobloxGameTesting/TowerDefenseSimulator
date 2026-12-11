local ServerStorage = game:GetService("ServerStorage")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TimerClass = {}
TimerClass.__index = TimerClass

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local ServerTagReplicator

if RunService:IsServer() then
	ServerTagReplicator = require(ServerStorage.Server.Modules.ServerTagReplicator)
else
	ServerTagReplicator = nil
end

local v = {}

function TimerClass.new(p, endTime, value, p2, p3, p4)
	local object = setmetatable({}, TimerClass)

	object.Maid = Maid.new()

	object.StartTime = p2 or workspace:GetServerTimeNow()
	object.EndTime = endTime
	object.LastTick = math.floor(object.StartTime)
	object.TimeScaled = p4 ~= false

	object.OnSecond = Signal.new()
	object.OnCountdown = Signal.new()
	object.OnFinish = Signal.new()

	object.TimePassSignals = {}

	object.PingRate = value or 1

	object.Maid:Mark(object.OnSecond)
	object.Maid:Mark(object.OnFinish)
	object.Maid:Mark(object.OnCountdown)

	object._type = p
	object._tick = 0
	object._pauseSources = {}
	object._pausedAt = nil

	if not p3 and RunService:IsServer() then
		object.Replicator = ServerTagReplicator.new(p, {
			Duration = endTime,
			TimeScaled = object.TimeScaled,
			StartTime = object.StartTime,
			EndTime = object.StartTime + endTime
		})

		object.Replicator.ReplicationFolder.Name = "TimerReplicator"
		object.Maid:Mark(object.Replicator)
	end

	v[object] = true

	object.Maid:Mark(function()
		v[object] = nil
	end)

	return object
end

function TimerClass:IsPaused(): boolean
	return next(self._pauseSources) ~= nil
end

function TimerClass:SetPaused(p: string, flag: boolean)
	if not self.Maid then
		return
	end

	local isPaused = self:IsPaused()
	self._pauseSources[p] = flag and true or nil
	local isPaused2 = self:IsPaused()

	if isPaused == isPaused2 then
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	if isPaused2 then
		self._pausedAt = serverTimeNow
	else
		self.LastTick += serverTimeNow - self._pausedAt
		self._pausedAt = nil
	end

	if self.Replicator then
		self.Replicator:Set("Paused", isPaused2)
	end
end

function TimerClass:AddTime(p: number)
	self.EndTime += p
end

function TimerClass:GetTimeLeft()
	return self.EndTime - self._tick
end

function TimerClass:SetTimeLeftToAtLeast(p)
	if p < self.EndTime - self._tick then
		self.EndTime = self._tick + p
	end
end

function TimerClass:Wait()
	return Promise.race({
		Promise.new(function(callback)
			self.OnFinish:Wait()
			callback()
		end),
		Promise.new(function(_, callback, callback2)
			while self.Maid ~= nil do
				if callback2() then
					return
				end

				task.wait()
			end

			callback("Timer cancelled")
		end)
	})
end

function TimerClass:Cancel()
	self.OnFinish:Fire()
	self:Destroy()
end

function TimerClass.GetTimePassedSignal(p, p2)
	local timePassSignal = p.TimePassSignals[p2]

	if timePassSignal then
		return timePassSignal
	end

	local v2 = Signal.new()
	p.Maid:Mark(v2)

	p.TimePassSignals[p2] = v2
	return v2
end

function TimerClass:Destroy()
	if self.Maid then
		self.Maid:Sweep()
		self.Maid = nil
	end
end

function TimerClass.clear()
	for k in v do
		k:Destroy()
	end
end

RunService.Heartbeat:Connect(function(dt)
	local serverTimeNow = workspace:GetServerTimeNow()

	for k in v do
		if k:IsPaused() then
			continue
		end

		local timeScale = k.TimeScaled ~= false and GameState.TimeScale or 1

		local v2 = k.PingRate / timeScale

		if timeScale == 0 then
			k.LastTick += dt
		end

		if v2 < serverTimeNow - k.LastTick and k.EndTime > k._tick then
			local v3 = (serverTimeNow - k.LastTick) * timeScale

			k._tick += v3
			local lastTick

			if v2 == 1 then
				lastTick = math.floor(serverTimeNow) or serverTimeNow
			else
				lastTick = serverTimeNow
			end

			k.LastTick = lastTick

			while k.PingRate <= v3 do
				v3 -= k.PingRate
				k.OnSecond:Fire(k.EndTime - k._tick)
			end

			if math.ceil(k.EndTime - k._tick) <= 5 then
				k.OnCountdown:Fire()
			end
		end

		if k._type == "ClientUITimer" then
			ReplicatedStorage.State.Timer.Time.Value = math.ceil(k.EndTime - k._tick)
		end

		for k2, timePassSignal in pairs(k.TimePassSignals) do
			if not (k2 <= k._tick) then
				continue
			end

			k.TimePassSignals[k2] = nil
			timePassSignal:Fire()
		end

		if not (k.EndTime <= k._tick) then
			continue
		end

		k.OnFinish:Fire()
		k:Destroy()
	end
end)

return TimerClass