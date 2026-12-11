local Signal = {}
Signal.__index = Signal
function Signal.__tostring(): string
	return "Signal"
end

local class = {}
class.__index = class
function class.__tostring(): string
	return "Connection"
end

function class.new(p)
	return (setmetatable(p, class))
end

function Signal.new(p)
	return (setmetatable({
		_active = true,
		logging = p == true,
		_functions = {}
	}, Signal))
end

function Signal:Connect(p)
	if self.logging == true then
		print("Signal connection made:\n", debug.traceback())
	end

	local v = debug.info(2, "n")
	local name = (not v or v == "") and "anonymous" or v
	local v2 = class.new({ _signal = self, _function = p, Connected = true, _name = name })

	self._functions[v2] = true

	return v2
end

function class:Disconnect()
	local signal = self._signal

	if signal then
		local functions = signal._functions

		if functions[self] then
			functions[self] = nil
			self._signal = nil
		end
	end

	self.Connected = false
end

function Signal:Fire(...)
	for k in self._functions do
		if self.logging then
			print("Signal fired:\n", debug.traceback())
		end

		if not k.Connected then
			continue
		end

		local v = k._function
		task.spawn(function(...)
			local success, result = xpcall(v, debug.traceback, ...)

			if not success then
				error(result, 0)
			end
		end, ...)
	end
end

function Signal:Once(callback)
	local connection = nil
	local flag = false
	connection = self:Connect(function(...)
		if flag then
			return
		end

		flag = true
		connection:Disconnect()
		callback(...)
	end)

	return connection
end

function Signal:Wait()
	local thread = coroutine.running()
	local connection = nil

	connection = self:Connect(function(...)
		connection:Disconnect()
		coroutine.resume(thread, ...)
	end)

	return coroutine.yield()
end

function Signal:Destroy()
	for connection in self._functions do
		connection:Disconnect()
	end
end

return Signal