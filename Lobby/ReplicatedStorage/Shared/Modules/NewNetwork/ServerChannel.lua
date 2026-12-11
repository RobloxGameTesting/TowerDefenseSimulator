local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local BehaviorAnalyzer = require(ServerStorage.Server.Modules.BehaviorAnalyzer)
local NetworkContainer = require(ReplicatedStorage.Shared.Modules.NewNetwork.NetworkContainer)
local RateLimiter = require(ServerStorage.Server.Modules.RateLimiter)
require(ReplicatedStorage.Shared.Modules.NewNetwork.Types)

local exploitService = nil
local function getExploitService()
	if exploitService then
		return exploitService
	end

	local success, result = pcall(function()
		return require(ServerStorage.Server.Services.Game.ExploitService)
	end)

	if success then
		exploitService = result
	end

	return exploitService
end

local ServerChannel = {}
ServerChannel.__index = ServerChannel

function ServerChannel.new(namespace: string, data)
	local self = setmetatable({}, ServerChannel)

	self._listeners = {}
	self._rateLimits = {}
	self.Namespace = namespace

	if not data then
		return self
	end

	if data.events then
		for _, event in ipairs(data.events) do
			NetworkContainer.getOrCreateEvent(namespace, event, "RemoteEvent")
		end
	end

	if data.unreliableEvents then
		for _, unreliableEvent in ipairs(data.unreliableEvents) do
			NetworkContainer.getOrCreateEvent(namespace, unreliableEvent, "UnreliableRemoteEvent")
		end
	end

	if data.functions then
		for _, v in ipairs(data.functions) do
			NetworkContainer.getOrCreateEvent(namespace, v, "RemoteFunction")
		end
	end

	if data.rateLimits then
		for k, rateLimit in data.rateLimits do
			self._rateLimits[k] = rateLimit
		end
	end

	return self
end

function ServerChannel:setRateLimit(p: string, burst: number, refill: number)
	self._rateLimits[p] = { burst = burst, refill = refill }
end

function ServerChannel:_wrapWithRateLimit(request: string, callback, flag: boolean?)
	local rateLimit = self._rateLimits[request]
	local v = self.Namespace .. "/" .. request
	local v2, v3

	if rateLimit then
		v2 = rateLimit.burst
		v3 = rateLimit.refill
	else
		v2 = 0
		v3 = 0
	end

	return function(p, ...)
		if rateLimit and not RateLimiter.consume(p, v, v2, v3) then
			if not exploitService then
				local success, result = pcall(function()
					return require(ServerStorage.Server.Services.Game.ExploitService)
				end)

				if success then
					exploitService = result
				end
			end

			local v4 = exploitService

			if v4 then
				v4.report(p, "rate_limit_exceeded:" .. v, "low", {
					channel = self.Namespace,
					request = request
				})
			end
		else
			BehaviorAnalyzer.recordCall(p, v)

			if not flag then
				return callback(p, ...)
			end

			local v4 = table.pack(callback(p, ...))
			BehaviorAnalyzer.recordOutcome(p, v, BehaviorAnalyzer.classifyResult(v4[1]))
			return table.unpack(v4, 1, v4.n)
		end
	end
end

function ServerChannel:Destroy()
	local namespace = NetworkContainer.getNamespace(self.Namespace)

	if namespace then
		namespace:Destroy()
	end

	self._listeners = {}
end

function ServerChannel:onEvent(p: string, p2)
	local event = NetworkContainer.getOrCreateEvent(self.Namespace, p, "RemoteEvent")

	local wrapWithRateLimit = self:_wrapWithRateLimit(p, p2)
	local onServerEventConnection = event.OnServerEvent:Connect(wrapWithRateLimit)

	if not self._listeners[p] then
		self._listeners[p] = {}
	end

	self._listeners[p][p2] = true

	return function()
		self._listeners[p][p2] = nil

		if onServerEventConnection.Connected then
			onServerEventConnection:Disconnect()
		end
	end
end

function ServerChannel:onUnreliableEvent(p: string, p2)
	local event = NetworkContainer.getOrCreateEvent(self.Namespace, p, "UnreliableRemoteEvent")

	local wrapWithRateLimit = self:_wrapWithRateLimit(p, p2)
	local onServerEventConnection = event.OnServerEvent:Connect(wrapWithRateLimit)

	if not self._listeners[p] then
		self._listeners[p] = {}
	end

	self._listeners[p][p2] = true

	return function()
		self._listeners[p][p2] = nil

		if onServerEventConnection.Connected then
			onServerEventConnection:Disconnect()
		end
	end
end

function ServerChannel:onInvoke(p: string, p2)
	local event = NetworkContainer.getOrCreateEvent(self.Namespace, p, "RemoteFunction")

	event.OnServerInvoke = self:_wrapWithRateLimit(p, p2, true)

	return function()
		if event.OnServerInvoke ~= nil then
			event.OnServerInvoke = nil
		end
	end
end

function ServerChannel:fireLocal(p: string, p2, ...)
	local listener = self._listeners[p]

	if not listener then
		return
	end

	for k in listener do
		k(p2, ...)
	end
end

function ServerChannel.fireAllClients(p, p2: string, ...)
	local event = NetworkContainer.getOrCreateEvent(p.Namespace, p2, "RemoteEvent")

	assert(event:IsA("RemoteEvent"), `{p.Namespace}:{p2} is not of event type: RemoteEvent`)

	event:FireAllClients(...)
end

function ServerChannel.fireClient(p, p2: string, player, ...)
	local event = NetworkContainer.getOrCreateEvent(p.Namespace, p2, "RemoteEvent")

	assert(event:IsA("RemoteEvent"), `{p.Namespace}:{p2} is not of event type: RemoteEvent`)

	event:FireClient(player, ...)
end

function ServerChannel.fireAllClientsUnreliable(p, p2: string, ...)
	local event = NetworkContainer.getOrCreateEvent(p.Namespace, p2, "UnreliableRemoteEvent")

	assert(event:IsA("UnreliableRemoteEvent"), `{p.Namespace}:{p2} is not of event type: UnreliableRemoteEvent`)

	event:FireAllClients(...)
end

function ServerChannel.fireClientUnreliable(p, p2: string, player, ...)
	local event = NetworkContainer.getOrCreateEvent(p.Namespace, p2, "UnreliableRemoteEvent")

	assert(event:IsA("UnreliableRemoteEvent"), `{p.Namespace}:{p2} is not of event type: UnreliableRemoteEvent`)

	event:FireClient(player, ...)
end

function ServerChannel.invokeClient(p, p2: string, player, ...)
	return NetworkContainer.getOrCreateEvent(p.Namespace, p2, "RemoteFunction"):InvokeClient(player, ...)
end

return ServerChannel