--!native
local Deferred = {}
Deferred.__index = Deferred

local class = {}
class.__index = class

function Deferred.new()
	return (setmetatable({ _active = true, _head = nil }, Deferred))
end

function Deferred.Is(p): boolean
	return typeof(p) == "table" and getmetatable(p) == Deferred
end

function Deferred:IsActive(): boolean
	return self._active == true
end

function Deferred:Connect(handler)
	assert(typeof(handler) == "function", "Must be function")

	if self._active ~= true then
		return (setmetatable({ Connected = false, _node = nil }, class))
	end

	local head = self._head

	local v = {
		_signal = self,
		_connection = nil,
		_handler = handler,
		_next = head,
		_prev = nil
	}

	if head ~= nil then
		head._prev = v
	end

	self._head = v

	local object = setmetatable({ Connected = true, _node = v }, class)

	v._connection = object

	return object
end

function Deferred:Once(callback)
	assert(typeof(callback) == "function", "Must be function")

	local connection = nil
	connection = self:Connect(function(...)
		if connection == nil then
			return
		end

		connection:Disconnect()
		connection = nil

		callback(...)
	end)

	return connection
end

Deferred.ConnectOnce = Deferred.Once

function Deferred:Wait()
	local thread = coroutine.running()

	local connection = nil
	connection = self:Connect(function(...)
		if connection == nil then
			return
		end

		connection:Disconnect()
		connection = nil

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

function Deferred:Fire(...)
	local v = self._head

	while v ~= nil do
		task.defer(v._handler, ...)

		v = v._next
	end
end

function Deferred:DisconnectAll()
	local v = self._head

	while v ~= nil do
		local connection = v._connection

		if connection ~= nil then
			connection.Connected = false
			connection._node = nil
			v._connection = nil
		end

		v = v._next
	end

	self._head = nil
end

function Deferred:Destroy()
	if self._active ~= true then
		return
	end

	self:DisconnectAll()
	self._active = false
end

function class:Disconnect()
	if self.Connected ~= true then
		return
	end

	self.Connected = false

	local node = self._node
	local prev = node._prev
	local nextNode = node._next

	if nextNode ~= nil then
		nextNode._prev = prev
	end

	if prev == nil then
		node._signal._head = nextNode
	else
		prev._next = nextNode
	end

	node._connection = nil
	self._node = nil
end
class.Destroy = class.Disconnect

return Deferred