local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local map = luaupolyfill.Map
local object = luaupolyfill.Object
local set = luaupolyfill.Set
local symbol = luaupolyfill.Symbol
local weakMap = luaupolyfill.WeakMap
local console = luaupolyfill.console

local promise = require(script.Parent:WaitForChild("promise"))

local HttpService = game:GetService("HttpService")

local isMetaEvent

local none = object.None

local v = weakMap.new()
local v2 = weakMap.new()
local v3 = weakMap.new()
local v4 = symbol("anyProducer")
local resolved = promise.resolve()

local listenerAdded = symbol("listenerAdded")
local listenerRemoved = symbol("listenerRemoved")

local v5 = symbol("metaEventsAllowed")

local isDebugEnabled = false

local function isSymbol(p): boolean -- 4 equivalent calls inferred from this helper
	return typeof(p) == "userdata" and tostring(p):match("Symbol%(.*%)") ~= nil
end

local function isCallable(value): boolean -- 1 equivalent call inferred from this helper
	if typeof(value) == "function" then
		return true
	elseif typeof(value) == "table" and typeof((getmetatable(value))) == "table" then
		return typeof(getmetatable(value).__call) == "function"
	else
		return false
	end
end

local function assertEventName(value, p)
	if typeof(value) ~= "string" and not isSymbol(value) and typeof(value) ~= "number" then -- inferred equivalent call
		error(err.new("`eventName` must be a string, symbol, or number"))
	end

	if isMetaEvent(value) and p ~= v5 then
		error(err.new("`eventName` cannot be meta event `listenerAdded` or `listenerRemoved`"))
	end
end

local function assertListener(value) -- 4 equivalent calls inferred from this helper
	if not isCallable(value) then -- inferred equivalent call
		error(err.new("listener must be a function"))
	end
end

local function getListeners(p, p2) -- 6 equivalent calls inferred from this helper
	local v6 = v2:get(p)

	if not v6:has(p2) then
		v6:set(p2, set.new())
	end

	return v6:get(p2)
end

local function getEventProducers(p, value)
	if typeof(value) ~= "string" and not isSymbol(value) and typeof(value) ~= "number" then -- inferred equivalent call
		value = v4
	end

	local v6 = v3:get(p)

	if not v6:has(value) then
		v6:set(value, set.new())
	end

	return v6:get(value)
end

local function enqueueProducers(object2, p, p2)
	local v6 = v3:get(object2)

	if v6:has(p) then
		for _, v7 in v6:get(p):ipairs() do
			v7:enqueue(p2)
		end
	end

	if v6:has(v4) then
		local all = promise.all({ promise.resolve(p), promise.resolve(p2) })

		for _, v7 in v6:get(v4):ipairs() do
			v7:enqueue(all)
		end
	end
end

local function iterator(p, p2)
	local v6 = not array.isArray(p2) and (p2 == nil and { none } or { p2 }) or p2
	local flag = false
	local function flush() end

	local v7 = {}

	local v8 = {
		enqueue = function(self, p3)
			table.insert(v7, p3)
			flush()
		end,
		finish = function(self)
			flag = true
			flush()
		end
	}

	for _, v9 in v6 do
		getEventProducers(p, v9):add(v8)
	end

	return {
		next = function(self)
			return promise.resolve():andThen(function()
				if v7 == nil then
					return { done = true }
				end

				if #v7 ~= 0 then
					return {
						done = false,
						value = promise.resolve((table.remove(v7, 1))):expect()
					}
				end

				if flag then
					v7 = nil
					return self:next()
				end

				promise.new(function(p3)
					flush = p3
				end):expect()

				return self:next()
			end)
		end,
		["return"] = function(_, ...)
			local v9 = ...
			local v10 = { ... }
			return promise.resolve():andThen(function()
				v7 = nil

				for _, v11 in v6 do
					getEventProducers(p, v11):delete(v8)
				end

				flush()

				if #v10 > 0 then
					return { done = true, value = v9:expect() }
				end

				return { done = true }
			end)
		end
	}
end

isMetaEvent = function(p): boolean
	return p == listenerAdded or p == listenerRemoved
end

local class = {}
class.__index = class
function class.new(p)
	local self = setmetatable({}, class)
	local v6 = p == nil and {} or p
	v:set(self, set.new())
	v2:set(self, map.new())
	v3:set(self, map.new())
	self.debug = boolean.toJSBoolean(v6.debug) and v6.debug or {}

	if self.debug.enabled == nil then
		self.debug.enabled = false
	end

	if not boolean.toJSBoolean(self.debug.logger) then
		function self.debug:logger(p2, p3, value, p4)
			xpcall(function()
				p4 = HttpService:JSONEncode(p4)
			end, function()
				p4 = ("Object with the following keys failed to stringify: %s"):format(array.join(object.keys(p4), ","))
			end)

			if isSymbol(value) or typeof(value) == "number" then -- inferred equivalent call
				value = tostring(value)
			end

			local universalTime = DateTime.now():ToUniversalTime()
			local formatted = ("%d:%d:%d.%d"):format(
				universalTime.Hour,
				universalTime.Minute,
				universalTime.Second,
				universalTime.Millisecond
			)

			console.log(("[%s][emittery:%s][%s] Event Name: %s\n\tdata: %s"):format(
				formatted,
				tostring(p2),
				tostring(p3),
				tostring(value),
				(tostring(p4))
			))
		end
	end

	return self
end

function class.getIsDebugEnabled()
	return isDebugEnabled
end

function class.setIsDebugEnabled(flag: boolean)
	isDebugEnabled = flag
end

function class:logIfDebugEnabled(p, p2, p3)
	if class.getIsDebugEnabled() or self.debug.enabled then
		self.debug:logger(p, self.debug.name, p2, p3)
	end
end

function class:on(p, listener)
	assertListener(listener) -- inferred equivalent call
	local v6 = not array.isArray(p) and { p } or p

	for _, eventName in v6 do
		assertEventName(eventName, v5)
		getListeners(self, eventName):add(listener) -- inferred equivalent call

		self:logIfDebugEnabled("subscribe", eventName, nil)

		if not isMetaEvent(eventName) then
			self:emit(listenerAdded, { eventName = eventName, listener = listener }, v5)
		end
	end

	return function()
		return self:off(v6, listener)
	end
end

function class:off(p, listener)
	assertListener(listener) -- inferred equivalent call

	for _, eventName in not array.isArray(p) and { p } or p do
		assertEventName(eventName, v5)
		getListeners(self, eventName):delete(listener) -- inferred equivalent call

		self:logIfDebugEnabled("unsubscribe", eventName, nil)

		if not isMetaEvent(eventName) then
			self:emit(listenerRemoved, { eventName = eventName, listener = listener }, v5)
		end
	end
end

function class:once(p)
	return promise.new(function(callback)
		local v6 = nil
		v6 = self:on(p, function(p2)
			v6()
			callback(p2)
		end)
	end)
end

function class.events(p, p2)
	local v6 = not array.isArray(p2) and { p2 } or p2

	for _, v7 in v6 do
		assertEventName(v7, v5)
	end

	return iterator(p, v6)
end

function class:emit(p, p2, p3)
	return promise.resolve():andThen(function()
		assertEventName(p, p3)

		self:logIfDebugEnabled("emit", p, p2)

		enqueueProducers(self, p, p2)
		local listeners = getListeners(self, p) -- inferred equivalent call
		local v6 = v:get(self)
		local joined = array.concat({}, array.from(listeners))
		local v7 = boolean.toJSBoolean(isMetaEvent(p)) and {} or array.concat({}, array.from(v6))

		resolved:andThen(function(...)
			return promise.delay(0):andThenReturn(...)
		end):expect()

		promise.all(array.concat({}, array.map(joined, function(callback)
			return promise.resolve():andThen(function()
				if listeners:has(callback) then
					return callback(p2)
				end
			end)
		end), array.map(v7, function(callback)
			return promise.resolve():andThen(function()
				if v6:has(callback) then
					return callback(p, p2)
				end
			end)
		end))):expect()
	end)
end

function class:emitSerial(p, p2, p3)
	return promise.resolve():andThen(function()
		assertEventName(p, p3)

		self:logIfDebugEnabled("emitSerial", p, p2)
		local listeners = getListeners(self, p) -- inferred equivalent call
		local v6 = v:get(self)
		local joined = array.concat({}, array.from(listeners))
		local joined2 = array.concat({}, array.from(v6))

		resolved:andThen(function(...)
			return promise.delay(0):andThenReturn(...)
		end):expect()

		for _, v7 in joined do
			if listeners:has(v7) then
				promise.resolve(v7(p2)):expect()
			end
		end

		for _, v7 in joined2 do
			if v6:has(v7) then
				promise.resolve(v7(p, p2)):expect()
			end
		end
	end)
end

function class:onAny(listener)
	assertListener(listener) -- inferred equivalent call
	self:logIfDebugEnabled("subscribeAny", nil, nil)

	v:get(self):add(listener)
	self:emit(listenerAdded, { listener = listener }, v5)
	return function()
		self:offAny(listener)
	end
end

function class.anyEvent(p)
	return iterator(p)
end

function class:offAny(listener)
	assertListener(listener) -- inferred equivalent call
	self:logIfDebugEnabled("unsubscribeAny", nil, nil)

	self:emit(listenerRemoved, { listener = listener }, v5)
	v:get(self):delete(listener)
end

function class:clearListeners(p)
	for _, v6 in not array.isArray(p) and (p == nil and { none } or { p }) or p do
		self:logIfDebugEnabled("clear", v6, nil)

		if typeof(v6) ~= "string" and not isSymbol(v6) and typeof(v6) ~= "number" then -- inferred equivalent call
			v:get(self):clear()

			for _, v7 in v2:get(self):values() do
				v7:clear()
			end

			for _, v7 in v3:get(self):values() do
				for _, v8 in v7:ipairs() do
					v8:finish()
				end

				v7:clear()
			end

			continue
		end

		getListeners(self, v6):clear() -- inferred equivalent call

		local eventProducers = getEventProducers(self, v6)

		for _, v7 in eventProducers:ipairs() do
			v7:finish()
		end

		eventProducers:clear()
	end
end

function class.listenerCount(p, p2)
	local total = 0

	for _, v6 in not array.isArray(p2) and (p2 == nil and { none } or { p2 }) or p2 do
		if typeof(v6) == "string" then
			total += v:get(p).size + getListeners(p, v6).size + getEventProducers(p, v6).size + getEventProducers(p).size -- inferred equivalent call
		else
			if v6 ~= nil and v6 ~= none then
				assertEventName(v6, v5)
			end

			total += v:get(p).size

			for _, v7 in v2:get(p):values() do
				total += v7.size
			end

			for _, v7 in v3:get(p):values() do
				total += v7.size
			end
		end
	end

	return total
end

class.listenerAdded = listenerAdded
class.listenerRemoved = listenerRemoved
return { default = class }