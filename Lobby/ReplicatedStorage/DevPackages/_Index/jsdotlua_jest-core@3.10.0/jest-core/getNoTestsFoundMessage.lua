local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean

require(script.Parent.Parent:WaitForChild("jest-types"))

local getNoTestFound = require(script.Parent:WaitForChild("getNoTestFound"))
local default = getNoTestFound.default

local getNoTestFoundPassWithNoTests = require(script.Parent:WaitForChild("getNoTestFoundPassWithNoTests"))
local default2 = getNoTestFoundPassWithNoTests.default

local getNoTestFoundVerbose = require(script.Parent:WaitForChild("getNoTestFoundVerbose"))
local default3 = getNoTestFoundVerbose.default
require(script.Parent:WaitForChild("types"))

local function getNoTestsFoundMessage(list, p)
	local jsBoolean = boolean.toJSBoolean(p.passWithNoTests)

	if boolean.toJSBoolean(p.passWithNoTests) then
		return { exitWith0 = jsBoolean, message = default2() }
	end

	local message

	if boolean.toJSBoolean(#list == 1 or p.verbose) then
		message = default3(list, p, jsBoolean)
	else
		message = default(list, p, jsBoolean)
	end

	return { exitWith0 = jsBoolean, message = message }
end

return { default = getNoTestsFoundMessage }