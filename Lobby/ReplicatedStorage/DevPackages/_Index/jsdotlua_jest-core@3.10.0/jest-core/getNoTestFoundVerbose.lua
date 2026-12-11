local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local object = luaupolyfill.Object

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local pluralize = require(script.Parent:WaitForChild("pluralize"))
local default = pluralize.default
require(script.Parent:WaitForChild("types"))

local function getNoTestFoundVerbose(p, data, flag: boolean)
	local mapped = array.map(p, function(p2)
		local v = p2.matches.stats == nil and {} or p2.matches.stats or {}
		local config = p2.context.config
		local joined = array.join(array.filter(array.map(object.keys(v), function(p3)
			if p3 == "roots" and #config.roots == 1 then
				return nil
			end

			local v2 = config[p3]

			if not boolean.toJSBoolean(v2) then
				return nil
			end

			local v3

			if array.isArray(v2) then
				v3 = array.join(v2, ", ")
			else
				v3 = tostring(v2)
			end

			local v4 = default("match", boolean.toJSBoolean(v[p3]) and v[p3] or 0, "es")
			return ("  %s: %s - %s"):format(p3, chalk.yellow(v3), (tostring(v4)))
		end), function(p3)
			return boolean.toJSBoolean(p3)
		end), "\n")

		if boolean.toJSBoolean(p2.matches.total) then
			return ("In %s\n"):format(chalk.bold((tostring(config.rootDir)))) .. ("  %s checked.\n"):format(default(
				"file",
				boolean.toJSBoolean(p2.matches.total) and p2.matches.total or 0,
				"s"
			)) .. joined
		end

		return ("No files found in %s.\n"):format((tostring(config.rootDir))) .. [[
Make sure Jest's configuration does not exclude this directory.
To set up Jest, make sure a package.json file exists.
Jest Documentation: https://jestjs.io/docs/configuration]]
	end)
	local v

	if data.runTestsByPath then
		v = ("Files: %s"):format(array.join(array.map(data.nonFlagArgs, function(p2)
			return ("\"%s\""):format((tostring(p2)))
		end), ", "))
	else
		v = ("Pattern: %s - 0 matches"):format(chalk.yellow(data.testPathPattern))
	end

	if boolean.toJSBoolean(flag) then
		return ("%s\n%s\n%s"):format(
			chalk.bold("No tests found, exiting with code 0"),
			tostring(array.join(mapped, "\n")),
			(tostring(v))
		)
	end

	return ("%s\n"):format(chalk.bold("No tests found, exiting with code 1")) .. "Run with `--passWithNoTests` to exit with code 0" .. "\n" .. array.join(mapped, "\n") .. "\n" .. v
end

return { default = getNoTestFoundVerbose }