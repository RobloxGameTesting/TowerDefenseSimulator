local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
RunService:IsStudio()

require(ReplicatedStorage.Shared.Modules.Maid)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
require(ReplicatedStorage.Shared.Modules.Signal)

local Thread = {}

Thread._yields = {}
Thread._functions = {}

function Thread.Add(p, callback, value)
	Thread._functions[p] = {
		f = function()
			callback()
		end,
		n = value or "Unnamed"
	}
end

function Thread.Remove(p)
	Thread._functions[p] = nil
end

function Thread.Wait(value)
	local thread = coroutine.running()

	tbl.insert(Thread._yields, {
		time = value or 1,
		clock = tick(),
		thread = thread
	})

	return coroutine.yield()
end

Scheduler.add("CustomThreads", RunService.Stepped, function()
	debug.profilebegin("Threads")
	debug.profilebegin("ThreadDelayedWaits")
	local now = tick()
	local yields = Thread._yields

	for i = #yields, 1, -1 do
		local yield = yields[i]

		if not (yield.time <= now - yield.clock) then
			continue
		end

		local thread = yield.thread

		if thread then
			coroutine.resume(thread)
		end

		yields[i] = yields[#yields]
		yields[#yields] = nil
	end

	debug.profileend()

	debug.profilebegin("ThreadFunctions")

	for _, v in pairs(Thread._functions) do
		debug.profilebegin("Step_" .. v.n)

		if v.t then
			if coroutine.status(v.t) == "dead" or not v.t then
				v.t = nil
			end
		else
			v.t = coroutine.create(v.f)
			local v2, v3 = coroutine.resume(v.t)
			v.s = v2
			v.m = v3
		end

		debug.profileend()
	end

	debug.profileend()
	debug.profileend()
end)

return Thread