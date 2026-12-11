local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local str = luaupolyfill.String

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-types"))
return {
	["BULLET"] = chalk.bold("● "),
	DOCUMENTATION_NOTE = ("  %s\n  https://jestjs.io/docs/configuration\n"):format(chalk.bold("Configuration Documentation:")),
	isJSONString = function(value)
		return value ~= nil and typeof(value) == "string" and str.startsWith(value, "{") and str.endsWith(value, "}")
	end
}