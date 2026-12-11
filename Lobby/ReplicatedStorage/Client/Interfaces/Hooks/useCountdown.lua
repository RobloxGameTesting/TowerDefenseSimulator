local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local useBinding = React.useBinding
local useEffect = React.useEffect

local v = {}
local v2 = nil

local function getTime() -- 2 equivalent calls inferred from this helper
	return RunService:IsRunning() and workspace:GetServerTimeNow() or tick()
end

local function removeTimer(p: string) -- 2 equivalent calls inferred from this helper
	v[p] = nil

	if not next(v) then
		v2 = nil
	end
end

local function stepTimers()
	local time = getTime() -- inferred equivalent call

	for k, v3 in v do
		local v4 = math.max(0, (math.ceil(v3.endTime - time)))
		v3.setState(v4)

		if v4 == 0 then
			removeTimer(k) -- inferred equivalent call
		end
	end
end

local function timerAdded() -- 1 equivalent call inferred from this helper
	if v2 then
		return
	end

	local guid = HttpService:GenerateGUID(false)
	v2 = guid

	task.spawn(function()
		while v2 == guid do
			stepTimers()
			task.wait(0.5)
		end
	end)
end

local function useCountdown(endTime: number?)
	local v3, setState = useBinding(0)

	useEffect(function()
		local v4 = endTime ~= nil
		local v5

		if v4 then
			v5 = endTime <= getTime() -- inferred equivalent call
		else
			v5 = v4
		end

		if not v4 or v5 then
			setState(0)
			return
		end

		local guid = HttpService:GenerateGUID(false)

		v[guid] = { setState = setState, endTime = endTime }
		timerAdded() -- inferred equivalent call
		return function()
			removeTimer(guid) -- inferred equivalent call
		end
	end, { endTime })

	return v3
end

return useCountdown