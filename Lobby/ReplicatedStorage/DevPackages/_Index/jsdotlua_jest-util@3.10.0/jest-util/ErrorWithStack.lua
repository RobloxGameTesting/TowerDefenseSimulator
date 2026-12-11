local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error

local object = setmetatable({}, { __index = err })
object.__index = object
function object.new(p: string?, callback, p2: number?)
	local stackTraceLimit = err.stackTraceLimit

	if p2 ~= nil and p2 ~= 0 then
		err.stackTraceLimit = math.max(p2, boolean.toJSBoolean(stackTraceLimit) and stackTraceLimit or 10)
	end

	local self = setmetatable(err.new(p), object)

	if err.captureStackTrace then
		err.captureStackTrace(self, callback)
	end

	err.stackTraceLimit = stackTraceLimit
	return self
end

return { default = object }