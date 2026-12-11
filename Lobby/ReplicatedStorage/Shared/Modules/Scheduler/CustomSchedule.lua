local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = {}

local function bindUpdateRateToSignal(p: string, fn)
	local v2 = Signal.new()
	local v3 = nil

	getmetatable(v2).__tostring = function()
		return `Signal {p}`
	end

	task.spawn(function()
		v3 = fn(v2)
	end)

	return v2, function()
		local v4 = v3
		v3 = nil

		if v4 then
			v4()
		end

		v2:Destroy()
	end
end

local function createScheduleFromHz(p: number)
	if v[p] then
		return v[p]
	end

	local v2 = bindUpdateRateToSignal(`{p}hz`, function(object)
		local flag = true
		local thread = task.spawn(function()
			while flag do
				task.wait(1 / p)
				object:Fire()
			end
		end)

		return function()
			flag = false
			thread.cancel(thread)
		end
	end)

	v[p] = v2
	return v2
end

local function createScheduleFromRunEvent(p)
	return p
end

return { createFromHz = createScheduleFromHz, createFromRunEvent = createScheduleFromRunEvent }