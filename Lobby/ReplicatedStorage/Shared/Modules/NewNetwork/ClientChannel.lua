local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local isRunning = RunService:IsRunning()

local NetworkContainer = require(ReplicatedStorage.Shared.Modules.NewNetwork.NetworkContainer)
require(ReplicatedStorage.Shared.Modules.NewNetwork.Types)

local ClientChannel = {}
ClientChannel.__index = ClientChannel

function ClientChannel.new(namespace: string)
	local self = setmetatable({}, ClientChannel)

	self._listeners = {}
	self._connections = {}

	self.Namespace = namespace

	return self
end

function ClientChannel:Destroy()
	for connection in self._connections do
		if connection.Connected then
			connection:Disconnect()
		end
	end

	self._listeners = {}
	self._connections = {}
end

function ClientChannel:_fireServer(p: string, p2: string, ...)
	NetworkContainer.getEvent(self.Namespace, p, p2):FireServer(...)
end

function ClientChannel:onEvent(p: string, onOnClientEvent)
	if not isRunning then
		return
	end

	local onClientEventConnection = NetworkContainer.getEvent(self.Namespace, p, "RemoteEvent").OnClientEvent:Connect(onOnClientEvent)

	if not self._listeners[p] then
		self._listeners[p] = {}
	end

	self._listeners[p][onOnClientEvent] = true
	self._connections[onClientEventConnection] = true

	return function()
		self._connections[onClientEventConnection] = nil
		self._listeners[p][onOnClientEvent] = nil

		if onClientEventConnection.Connected then
			onClientEventConnection:Disconnect()
		end
	end
end

function ClientChannel:onUnreliableEvent(p: string, onOnClientEvent)
	if not isRunning then
		return
	end

	local onClientEventConnection = NetworkContainer.getEvent(self.Namespace, p, "UnreliableRemoteEvent").OnClientEvent:Connect(onOnClientEvent)

	if not self._listeners[p] then
		self._listeners[p] = {}
	end

	self._listeners[p][onOnClientEvent] = true

	return function()
		self._listeners[p][onOnClientEvent] = nil

		if onClientEventConnection.Connected then
			onClientEventConnection:Disconnect()
		end
	end
end

function ClientChannel.onInvoke(p, p2: string, onClientInvoke)
	if not isRunning then
		return
	end

	local event = NetworkContainer.getEvent(p.Namespace, p2, "RemoteFunction")

	event.OnClientInvoke = onClientInvoke

	return function()
		if event.OnClientInvoke == onClientInvoke then
			event.OnClientInvoke = nil
		end
	end
end

function ClientChannel:fireLocal(p: string, ...)
	local listener = self._listeners[p]

	if not listener then
		return
	end

	for k in listener do
		k(...)
	end
end

function ClientChannel:fireServer(p: string, ...)
	self:_fireServer(p, "RemoteEvent", ...)
end

function ClientChannel:fireUnreliableServer(p: string, ...)
	self:_fireServer(p, "UnreliableRemoteEvent", ...)
end

function ClientChannel.invokeServer(p, p2: string, ...)
	return NetworkContainer.getEvent(p.Namespace, p2, "RemoteFunction"):InvokeServer(...)
end

return ClientChannel