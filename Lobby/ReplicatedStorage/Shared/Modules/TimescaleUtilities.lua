local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local TimescaleUtilities = {}

local isServer = RunService:IsServer()

local object = setmetatable({}, { __mode = "kv" })
local object2 = setmetatable({}, { __mode = "kv" })

local function currentTimeScale() -- 2 equivalent calls inferred from this helper
	if isServer then
		return GameState.TimeScale or 1
	end

	local state = GameState.State
	return state and state.TimeScale or GameState.TimeScale or 1
end

function TimescaleUtilities._registerNPCThread(thread: thread, p)
	if thread then
		object[thread] = p
	end
end

function TimescaleUtilities._registerNPCSubThread(thread: thread, p)
	if thread then
		object2[thread] = p
	end
end

function TimescaleUtilities.Wait(value: number)
	local v = value or 1 / 60
	local thread = coroutine.running()
	local v2 = object[thread]

	if v2 then
		v2._threadDelayRemaining = (v2._threadDelayRemaining or 0) + v

		coroutine.yield()
		return v
	else
		local v3 = v2 or object2[thread]
		local v4 = v

		while v4 > 0 do
			local v5 = task.wait()
			local v6

			if v3 and not v3.TimeScaled then
				v6 = 1
			else
				v6 = currentTimeScale() -- inferred equivalent call
			end

			v4 -= v5 * v6
		end

		return v
	end
end

function TimescaleUtilities.Delay(p: number, callback)
	local thread = coroutine.running()
	local v = object[thread] or object2[thread]

	local thread2 = task.spawn(function()
		TimescaleUtilities.Wait(p)
		callback()
	end)

	if v then
		TimescaleUtilities._registerNPCSubThread(thread2, v)
	end

	return thread2
end

function TimescaleUtilities.DelayPromise(p: number)
	local thread = coroutine.running()
	local v = object[thread] or object2[thread]

	return TypedPromise.new(function(callback, _, callback2)
		local thread2 = task.spawn(function()
			TimescaleUtilities.Wait(p)
			callback()
		end)

		callback2(function()
			task.cancel(thread2)
		end)

		if v then
			TimescaleUtilities._registerNPCSubThread(thread2, v)
		end
	end)
end

function TimescaleUtilities.ConditionalDelay(p: number, callback, callback2)
	local v = p

	local thread = coroutine.running()
	local v2 = object[thread] or object2[thread]

	local thread2 = task.spawn(function()
		while v > 0 do
			if not callback() then
				return
			end

			local v3 = v
			v = v3 - task.wait() * currentTimeScale() -- inferred equivalent call
		end

		callback2()
	end)

	if v2 then
		TimescaleUtilities._registerNPCSubThread(thread2, v2)
	end

	return thread2
end

function TimescaleUtilities.GetScaledTime(p: number)
	return p / GameState.TimeScale
end

function TimescaleUtilities.CleanUp(instance, value: number, callback)
	TimescaleUtilities.Delay(value or 0, function()
		instance:Destroy()

		if callback then
			callback()
		end
	end)
end

return TimescaleUtilities