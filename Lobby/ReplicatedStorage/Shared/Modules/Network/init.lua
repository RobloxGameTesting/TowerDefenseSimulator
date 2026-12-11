local RunService = game:GetService("RunService")

local isServer = RunService:IsServer()
local isRunning = RunService:IsRunning()
local v

if isRunning then
	if isServer then
		v = require(script.Server)
	else
		v = require(script.Client)
	end
else
	v = require(script:WaitForChild("Dummy"))
end

local object = setmetatable({ Channels = {} }, { __index = v })

object:Initialize()

local function merge(...)
	local result = {}

	for _, v2 in pairs({ ... }) do
		for k, v3 in pairs(v2) do
			result[k] = v3
		end
	end

	return result
end

function object.Channel(channel2: string)
	local channel = object.Channels[channel2]

	if channel then
		return channel
	end

	local v2 = {}

	local self = setmetatable(merge(object, { Channel = channel2 }), { __index = v })

	function self:Broadcast(p: string, ...)
		local v3 = v2[p]

		if v3 then
			return v3(...)
		end
	end

	function self.On(_, p: string, callback)
		v2[p] = callback

		return function()
			v2[p] = nil
		end
	end

	object.Channels[channel2] = self

	return self
end

local NetworkMiddleware, BehaviorAnalyzer

if isServer and isRunning then
	local ServerStorage = game:GetService("ServerStorage")
	NetworkMiddleware = require(ServerStorage:WaitForChild("Server").Modules.NetworkMiddleware)
	BehaviorAnalyzer = require(ServerStorage:WaitForChild("Server").Modules.BehaviorAnalyzer)
else
	NetworkMiddleware = nil
	BehaviorAnalyzer = nil
end

function object.Emit(p, value: string, value2: string, ...)
	if typeof(value) ~= "string" or typeof(value2) ~= "string" then
		return
	end

	debug.profilebegin("NetworkEmit")

	local channel = p.Channels[value]

	if not channel then
		debug.profileend()
		return
	end

	local v2 = nil
	local v3 = nil

	if NetworkMiddleware then
		debug.profilebegin("NetworkMiddleware")

		local player = ...

		if typeof(player) == "Instance" and player:IsA("Player") then
			if NetworkMiddleware.allow(player, value, value2) then
				v2 = value .. "/" .. value2
				BehaviorAnalyzer.recordCall(player, v2)
				v3 = player
			else
				debug.profileend()
				debug.profileend()
				return
			end
		end

		debug.profileend()
	end

	debug.profilebegin("NetworkBroadcast")
	local v4 = table.pack(channel:Broadcast(value2, ...))
	debug.profileend()

	if BehaviorAnalyzer and v3 and v2 then
		debug.profilebegin("NetworkBehaviorOutcome")
		local classifyResult = BehaviorAnalyzer.classifyResult(v4[1])
		BehaviorAnalyzer.recordOutcome(v3, v2, classifyResult)
		debug.profileend()
	end

	debug.profileend()
	return table.unpack(v4, 1, v4.n)
end

return object