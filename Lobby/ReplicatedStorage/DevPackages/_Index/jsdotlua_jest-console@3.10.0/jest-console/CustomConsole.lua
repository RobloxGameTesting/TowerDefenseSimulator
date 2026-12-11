local Console = require(script.Parent:WaitForChild("Console"))
local default = Console.default

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local inspect = luaupolyfill.util.inspect

local helpers = require(script.Parent:WaitForChild("helpers"))
local format = helpers.format
local formatWithOptions = helpers.formatWithOptions

require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local clearLine = jestutil.clearLine
local formatTime = jestutil.formatTime

require(script.Parent:WaitForChild("types"))

local object = setmetatable({}, { __index = default })
object.__index = object

function object.new(stdout, stderr, callback)
	local self = setmetatable(default.new(stdout, stderr), object)

	local fn = callback == nil and function(_, p)
		return p
	end or callback

	self._counters = {}
	self._timers = {}
	self._groupDepth = 0
	self.Console = default

	self._stdout = stdout
	self._stderr = stderr

	self._formatBuffer = fn

	return self
end

function object:_log(p, p2: string)
	clearLine(self._stdout)

	default.log(self, self._formatBuffer(p, ("  "):rep(self._groupDepth) .. p2))
end

function object:_logError(p, p2: string)
	clearLine(self._stderr)

	default.error(self, self._formatBuffer(p, ("  "):rep(self._groupDepth) .. p2))
end

function object:assert(p, p2)
	xpcall(function()
		assert(p)
	end, function(p3)
		local v = p2 == nil and "" or " " .. tostring(p2)

		self:_logError("assert", tostring(p3) .. v)
	end)
end

function object:count(p: string?)
	local v = p == nil and "default" or p

	if self._counters[v] == nil then
		self._counters[v] = 0
	end

	self._counters[v] += 1
	self:_log("count", format("%s: %s", v, self._counters[v]))
end

function object:countReset(p: string?)
	local v = p == nil and "default" or p
	self._counters[v] = 0
end

function object:debug(p, ...)
	self:_log("debug", format(p, ...))
end

function object:dir(p, options)
	local v = options or {}
	self:_log("dir", formatWithOptions(v, (inspect(p, v))))
end

function object:dirxml(p, ...)
	self:_log("dirxml", format(p, ...))
end

function object:error(p, ...)
	self:_logError("error", format(p, ...))
end

function object:group(p: string?, ...)
	self._groupDepth += 1

	if boolean.toJSBoolean(p) or #{ ... } > 0 then
		self:_log("group", chalk.bold(format(p, ...)))
	end
end

function object:groupCollapsed(p: string?, ...)
	self._groupDepth += 1

	if boolean.toJSBoolean(p) or #{ ... } > 0 then
		self:_log("groupCollapsed", chalk.bold(format(p, ...)))
	end
end

function object:groupEnd()
	if self._groupDepth > 0 then
		self._groupDepth -= 1
	end
end

function object:info(p, ...)
	self:_log("info", format(p, ...))
end

function object:log(p, ...)
	self:_log("log", format(p, ...))
end

function object:time(p: string?)
	local v = p == nil and "default" or p

	if self._timers[v] ~= nil then
		return
	end

	self._timers[v] = DateTime.now()
end

function object:timeEnd(p: string?)
	local v = p == nil and "default" or p
	local timer = self._timers[v]

	if boolean.toJSBoolean(timer) then
		self:_log(
			"time",
			format("%s: %s", v, formatTime(DateTime.now().UnixTimestampMillis - timer.UnixTimestampMillis))
		)
		self._timers[v] = nil
	end
end

function object:timeLog(p: string?, ...)
	local v = p == nil and "default" or p
	local timer = self._timers[v]

	if boolean.toJSBoolean(timer) then
		self:_log(
			"time",
			format("%s: %s", v, formatTime(DateTime.now().UnixTimestampMillis - timer.UnixTimestampMillis), ...)
		)
	end
end

function object:warn(p, ...)
	self:_logError("warn", format(p, ...))
end

function object.getBuffer(_): nil
	return nil
end

return { default = object }