local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local pluralize = require(script.Parent:WaitForChild("pluralize"))
local default = pluralize.default
require(script.Parent:WaitForChild("types"))

local function getNoTestFound(list, data, flag: boolean)
	local reduced = array.reduce(list, function(p: number, p2)
		return p + (boolean.toJSBoolean(p2.matches.total) and p2.matches.total or 0)
	end, 0)
	local v

	if boolean.toJSBoolean(data.runTestsByPath) then
		v = ("Files: %s"):format((tostring(array.join(array.map(data.nonFlagArgs, function(p)
			return ("\"%s\""):format((tostring(p)))
		end), ", "))))
	else
		v = ("Pattern: %s - 0 matches"):format(chalk.yellow(data.testPathPattern))
	end

	if boolean.toJSBoolean(flag) then
		return ("%s\n"):format(chalk.bold("No tests found, exiting with code 0")) .. ("In %s"):format(chalk.bold(data.rootDir)) .. "\n" .. ("  %s checked across %s. Run with `--verbose` for more details."):format(
			tostring(default("file", reduced, "s")),
			(tostring(default("project", #list, "s")))
		) .. ("\n%s"):format((tostring(v)))
	end

	return ("%s\n"):format(chalk.bold("No tests found, exiting with code 1")) .. "Run with `--passWithNoTests` to exit with code 0" .. "\n" .. ("In %s"):format(chalk.bold(data.rootDir)) .. "\n" .. ("  %s checked across %s. Run with `--verbose` for more details."):format(
		tostring(default("file", reduced, "s")),
		(tostring(default("project", #list, "s")))
	) .. ("\n%s"):format((tostring(v)))
end

return { default = getNoTestFound }