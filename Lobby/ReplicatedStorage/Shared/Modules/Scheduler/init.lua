local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FixedStep = require(script.FixedStep)
local NoYield = require(ReplicatedStorage.Shared.Modules.NoYield)
local Profiler = require(script.Profiler)

local Scheduler = {}
Scheduler.customSchedule = require(script.CustomSchedule)
Scheduler.disabledSystems = {}
Scheduler.profiles = Profiler.profiles
Scheduler._connections = {}
Scheduler._callbacks = {}
Scheduler._callbackNames = {}
Scheduler.noYieldChecksEnabled = false
local matches = {}
local function getSignalName(p) -- 2 equivalent calls inferred from this helper
	if matches[p] then
		return matches[p]
	end

	local match = tostring(p):match("^Signal%s(.+)$")
	assert(match, "Unable to get signal name")

	matches[p] = match
	return match
end

local count = 0
local function getId()
	count += 1
	return string.format("%02x", count)
end

function Scheduler._execute(p, ...)
	local callback = Scheduler._callbacks[p]

	if not callback then
		return
	end

	local disabledSystems = Scheduler.disabledSystems

	for callback2, v in callback do
		if disabledSystems[v] then
			continue
		end

		local success, result = xpcall(callback2, debug.traceback, ...)

		if not success then
			warn(result)
		end
	end
end

function Scheduler._addContext(object): boolean
	if Scheduler._connections[object] then
		return false
	end

	local signalName = getSignalName(object) -- inferred equivalent call

	if not Profiler.profiles[signalName] then
		Profiler.profiles[signalName] = {}
	end

	Scheduler._connections[object] = object:Connect(function(...)
		Scheduler._execute(object, ...)
	end)

	return true
end

function Scheduler.getProfile(p: string, p2: string)
	return Profiler.getProfile(p2, p)
end

function Scheduler.profileCallback(p: string, callback, ...)
	local lastTime = os.clock()
	callback(...)
	Profiler.updateProfile(p, "Custom", os.clock() - lastTime)
end

function Scheduler.customProfile(p: string, p2: number)
	Profiler.updateProfile(p, "Custom", p2)
end

function Scheduler.profile(p: string, p2: string, p3: number)
	Profiler.updateProfile(p, p2, p3)
end

function Scheduler.setNoYieldChecksEnabled(noYieldChecksEnabled: boolean)
	Scheduler.noYieldChecksEnabled = noYieldChecksEnabled
end

local function runCallback(callback, ...)
	if Scheduler.noYieldChecksEnabled then
		return NoYield(callback, ...)
	end

	return callback(...)
end

local function runProfiledCallback(p: string, p2: string, p3, ...)
	local lastTime = os.clock()
	local success, result = xpcall(runCallback, debug.traceback, p3, ...)
	Profiler.updateProfile(p, p2, os.clock() - lastTime)

	if not success then
		error(result, 0)
	end
end

function Scheduler.add(p: string, p2, callback)
	Scheduler._addContext(p2)

	if not Scheduler._callbacks[p2] then
		Scheduler._callbacks[p2] = {}
	end

	if not Scheduler._callbackNames[p2] then
		Scheduler._callbackNames[p2] = {}
	end

	local signalName = getSignalName(p2) -- inferred equivalent call

	local function profiledCallback(...)
		runProfiledCallback(p, signalName, callback, ...)
	end

	local v = Scheduler._callbackNames[p2][p]

	if v then
		Scheduler._callbacks[p2][v] = nil
		Profiler.removeProfile(p, signalName)
	end

	Scheduler._callbacks[p2][profiledCallback] = p
	Scheduler._callbackNames[p2][p] = profiledCallback

	return function()
		if Scheduler._callbackNames[p2] and Scheduler._callbackNames[p2][p] == profiledCallback then
			Scheduler._callbackNames[p2][p] = nil
		end

		if Scheduler._callbacks[p2] and Scheduler._callbacks[p2][profiledCallback] == p then
			Scheduler._callbacks[p2][profiledCallback] = nil
			Profiler.removeProfile(p, signalName)
		end
	end
end

function Scheduler.addDynamic(p: string, p2, callback)
	local add = Scheduler.add
	count += 1
	return add(`{p}_{string.format("%02x", count)}`, p2, callback)
end

local v = {
	[Enum.StepFrequency.Hz1] = 1,
	[Enum.StepFrequency.Hz5] = 0.2,
	[Enum.StepFrequency.Hz10] = 0.1,
	[Enum.StepFrequency.Hz15] = 1 / 15,
	[Enum.StepFrequency.Hz30] = 1 / 30,
	[Enum.StepFrequency.Hz60] = 1 / 60
}

function Scheduler.bindToSimulation(p: string, callback, p2, _: number?)
	if not Profiler.profiles.Simulation then
		Profiler.profiles.Simulation = {}
	end

	local function profiledCallback(p3: number)
		if Scheduler.disabledSystems[p] then
			return
		end

		runProfiledCallback(p, "Simulation", callback, p3)
	end

	local v2, v3 = FixedStep(v[p2 or Enum.StepFrequency.Hz30] or 1 / 30, profiledCallback)
	local heartbeatConnection = RunService.Heartbeat:Connect(v2)

	return function()
		v3()
		heartbeatConnection:Disconnect()
		Profiler.removeProfile(p, "Simulation")
	end
end

function Scheduler.bindToSimulationDynamic(p: string, callback, p2, p3: number?)
	local bindToSimulation = Scheduler.bindToSimulation
	count += 1
	return bindToSimulation(`{p}_{string.format("%02x", count)}`, callback, p2, p3)
end

function Scheduler.stop()
	for _, connection in Scheduler._connections do
		connection:Disconnect()
	end

	Scheduler._connections = {}
	Scheduler._callbacks = {}
	Scheduler._callbackNames = {}
end

function Scheduler.clear(_)
	Scheduler.stop()
	Scheduler.profiler = {}
end

return Scheduler