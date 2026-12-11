local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local object = setmetatable({}, { __index = err })
object.__index = object
function object.new(p: string, p2: string, p3: string?)
	local self = setmetatable(err.new(), object)
	local v = (p3 == nil or not boolean.toJSBoolean(p3)) and "\n" or "\n\n" .. p3
	self.name = ""
	self.message = chalk.red(chalk.bold(p) .. ":\n\n" .. p2 .. v)

	return self
end

return { ValidationError = object }