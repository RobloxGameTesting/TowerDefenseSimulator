local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local getProjectDisplayName = require(script.Parent:WaitForChild("getProjectDisplayName"))
local default = getProjectDisplayName.default

local function getProjectNamesMissingWarning(p, p2)
	local count = #array.filter(p, function(p3): boolean
		return not boolean.toJSBoolean(default(p3))
	end)

	if count == 0 then
		return nil
	end

	local v = {}

	if boolean.toJSBoolean(p2.selectProjects) then
		table.insert(v, "--selectProjects")
	end

	if boolean.toJSBoolean(p2.ignoreProjects) then
		table.insert(v, "--ignoreProjects")
	end

	return chalk.yellow(("You provided values for %s but %s.\n"):format(
		tostring(array.join(v, " and ")),
		count == 1 and "a project does not have a name" or ("%s projects do not have a name"):format((tostring(count)))
	) .. "Set displayName in the config of all projects in order to disable this warning.\n")
end

return { default = getProjectNamesMissingWarning }