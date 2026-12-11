local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Modifiers

if RunService:IsServer() then
	Modifiers = require(ServerStorage.Server.Modules.Modifiers)
else
	Modifiers = nil
end

local class = {}
class.__index = class
class.HookType = Enum2.HookType
class.MiddlewarePriority = Enum2.MiddlewarePriority

class.Boundedness = { Inbound = "1", Outbound = "2" }

local isServer = RunService:IsServer()

local function makeGuid() -- 2 equivalent calls inferred from this helper
	return string.gsub(HttpService:GenerateGUID(false), "-", "")
end

function class.new(options)
	local v = options or {}
	local object = setmetatable({}, class)

	object._dontClean = v.dontClean

	object.Maid = Maid.new()
	object._hooks = {}
	object._hooksById = {}
	object._cleanupsById = {}

	object.Maid:Mark(function()
		object._hooks = {}
	end)

	if v.useModifiers then
		object.Modifiers = Modifiers.new({}, ReplicatedStorage)
		object.Modifiers:SetName("Modifiers")
	end

	if not isServer then
		object._cleanUp = Network.Channel("Middleware"):On("Clean", function()
			object:Clean()
		end)
	end

	return object
end

function class:Record()
	self._recording = {}
end

function class:MakeCheckpoint()
	assert(self._recording, "Middleware is not recording.")

	local recording = self._recording
	self._recording = nil

	return function()
		for k in recording do
			self:RemoveById(k)
		end
	end
end

function class:Hook(p: number, p2: string, callback, p3: number?, value: number?, p4: number?)
	local v = p4 or Enum2.MiddlewarePriority.Stack

	if not self._hooks[p] then
		self._hooks[p] = {}
	end

	if not self._hooks[p][p2] then
		self._hooks[p][p2] = {}
	end

	self._hooks[p][p2][#self._hooks[p][p2] + 1] = { callback, value or 1, v }
	table.sort(self._hooks[p][p2], function(a, b): boolean
		return a[2] < b[2]
	end)
	local v2 = p3 or makeGuid() -- inferred equivalent call

	if self._hooksById[v2] then
		v2 = makeGuid() -- inferred equivalent call
	end

	if v2 then
		self._hooksById[v2] = { p, p2, callback, v2, value }

		if self._recording then
			self._recording[v2] = true
		end

		if self.Modifiers then
			self.Modifiers:Add((tostring(v2)))
		end
	end

	return function()
		self:RemoveById(v2)
	end
end

function class:RemoveById(p: number)
	local hook = self._hooksById[p]

	if not hook then
		warn(`Found no hook with id {p}`)
		return
	end

	if self._cleanupsById[p] then
		self._cleanupsById[p]:Sweep()
	end

	self:RemoveHook(unpack(hook))
end

function class:ClearHooks(p: number)
	if not self._hooks[p] then
		return
	end

	self._hooks[p] = {}
end

function class:RemoveHook(p: number, p2: string, callback, p3: number?)
	if not self._hooks[p] then
		warn(string.format("Hook %s does not exist.", (tostring(p))))
		return
	end

	if not self._hooks[p][p2] then
		warn(string.format("Hook %s does not have an inbound or outbound hook.", (tostring(p))))

		return
	end

	for k, v in pairs(self._hooks[p][p2]) do
		if v[1] == callback then
			table.remove(self._hooks[p][p2], k)
			break
		end
	end

	if p3 and self.Modifiers then
		self.Modifiers:Remove((tostring(p3)))
	end
end

function class:RunHooks(p, p2: string, p3: string, ...)
	if not (self._hooks[p2] and self._hooks[p2][p3]) then
		return
	end

	for _, v in ipairs(self._hooks[p2][p3]) do
		v[1](p, ...)
	end
end

function class:RunFunction(p: string, p2, callback, ...)
	if not self._hooks[p] then
		return callback(...)
	end

	local v = { ... }

	local v2 = self._hooks[p][class.Boundedness.Inbound]

	if v2 then
		for _, v3 in ipairs(v2) do
			v = { v3[1](p2, table.unpack(v)) }

			if v3[3] == Enum2.MiddlewarePriority.Replace then
				break
			end
		end
	end

	local v3 = { callback(table.unpack(v)) }

	local v4 = self._hooks[p][class.Boundedness.Outbound]

	if v4 then
		for _, v5 in ipairs(v4) do
			v3 = { v5[1](p2, table.unpack(v3)) }

			if v4[3] == Enum2.MiddlewarePriority.Replace then
				break
			end
		end
	end

	return table.unpack(v3)
end

function class:Destroy()
	self:Clean(true)

	if self._cleanUp then
		self._cleanUp()
		self._cleanUp = nil
	end

	self.Maid = nil
end

function class:Clean(flag: boolean?)
	if not flag and self._dontClean then
		return
	end

	if self.Maid then
		self.Maid:Sweep()
		self.Maid:Mark(function()
			self._hooks = {}
		end)
	end

	if self.Modifiers then
		self.Modifiers:Clear()
	end

	if isServer then
		Network.Channel("Middleware"):FireAllClients("Clean")
	end
end

return class.new({ useModifiers = isServer })