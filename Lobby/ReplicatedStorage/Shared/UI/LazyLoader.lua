local class = {}
class.__index = class

function class.new(object)
	local init = object and object.init

	local function load(callback)
		if init then
			init(object, callback)
		else
			callback()
		end
	end

	return (setmetatable({
		_load = load,
		_loading = false,
		_loaded = false,
		_initialized = not init,
		_awaiters = {},
		_object = object
	}, class))
end

function class:isInitialized()
	return self._initialized
end

function class:isLoaded()
	return not self._loading and self._initialized
end

function class:resolve()
	local awaiters = self._awaiters
	self._awaiters = {}

	for _, awaiter in awaiters do
		coroutine.resume(awaiter)
	end
end

function class:await()
	if not self._loaded then
		table.insert(self._awaiters, coroutine.running())
		coroutine.yield()
	end
end

function class:load()
	if self._loading or self._initialized then
		return nil
	end

	self._loading = true

	self._load(function()
		if self._initialized then
			return nil
		end

		self._initialized = true
		self._loading = false
		self._loaded = true

		task.spawn(function()
			self:resolve()
		end)
	end)
end

function class:get()
	if not self:isInitialized() then
		self:load()
	end

	if not self:isLoaded() then
		self:await()
	end

	return self._object
end

return function(p)
	local v = class.new(p)

	return (setmetatable({}, {
		__index = function(_, p2)
			if p2 == "LazyLoaded" then
				return v._loaded
			elseif p2 == "init" then
				return function()
					return v:get()
				end
			end

			return v._object[p2]
		end,
		__newindex = function(_, p2, p3)
			v._object[p2] = p3
		end
	}))
end