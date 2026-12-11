local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local v = {}

local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v2 = RunService:IsServer() and "Server" or "Client"

local function resultHandler(thread: thread, p: string, flag: boolean, ...)
	if not flag then
		local v3 = ...
		error(debug.traceback(thread, v3), 2)
	end

	if coroutine.status(thread) ~= "dead" then
		warn(`"{p}" yielded the main {v2} thread. This might not be the name of the module actually yielding.`)
	end

	return ...
end

local function noYield(p: string, Require, ...)
	local v3 = { ... }

	local v4 = nil
	local v5 = false

	local thread = coroutine.create(function()
		v4 = Require(unpack(v3))
		v5 = true

		return v4
	end)

	resultHandler(thread, p, coroutine.resume(thread, ...))

	while not (v5 or v4) do
		task.wait()
	end

	return v4
end

local function stringRequire(p: string)
	if typeof(p) == "string" then
		return v[p]
	end

	return noYield(p:GetFullName(), require, p)
end

local function registerDebug(_: string, _) end

local function registerModuleOrService(p: string, list)
	local v3

	if type(list) == "table" then
		v3 = rawget(list, 1) == "Service"
	else
		v3 = false
	end

	if not v3 then
		v[p] = list

		return
	end

	local v4 = false

	task.defer(function()
		if list[2] then
			v[p] = list[2]()
		end

		v4 = true
	end)

	task.delay(5, function()
		if not v4 then
			warn(`Service {p} is taking a while to load...`)
		end
	end)
end

local function mapPath(item: string, instance)
	for _, childName in pairs(string.split(item, "/")) do
		instance = instance:WaitForChild(childName)
	end

	return instance, instance.Name
end

RunService:IsServer()
local Globals = {}

function Globals.register(p, items)
	for _, item in items do
		local v3, v4 = mapPath(item, p)
		registerModuleOrService(v4, noYield(v4, require, v3))
	end
end
function Globals.registerSingle(p: string, instance)
	registerModuleOrService(p, noYield(instance:GetFullName(), require, instance))
end
function Globals.get()
	return tbl, Math, stringRequire
end

return Globals