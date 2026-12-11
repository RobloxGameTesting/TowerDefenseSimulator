local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local str = luaupolyfill.String

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local jestvalidate = require(script.Parent.Parent:WaitForChild("jest-validate"))
local validationError = jestvalidate.ValidationError

local utils = require(script.Parent:WaitForChild("utils"))
local bullet = utils.BULLET
local DOCUMENTATION_NOTE = utils.DOCUMENTATION_NOTE

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local json = jestrobloxshared.nodeUtils.JSON

local validateArrayReporter

local v = { "table", "ModuleScript" }

local formatted = ("%sReporter Validation Error"):format((tostring(bullet)))

local function createReporterError(p: number, value)
	local v2 = ("  Reporter at index %s must be of type:\n"):format((tostring(p))) .. ("    %s\n"):format(chalk.green(chalk.bold(array.join(v, " or ")))) .. "  but instead received:\n" .. ("    %s"):format(chalk.red(chalk.bold(getType(value))))
	return validationError.new(formatted, v2, DOCUMENTATION_NOTE)
end

local ReporterValidationErrors = {}
ReporterValidationErrors.createReporterError = createReporterError

local function createArrayReporterError(list, p: number, p2: number, p3, p4: string, p5: string)
	local v2 = ("  Unexpected value for %s "):format(p5) .. ("at index %s of reporter at index %s\n"):format(
		tostring(p2),
		(tostring(p))
	) .. "  Expected:\n" .. ("    %s\n"):format(chalk.red(chalk.bold(p4))) .. "  Got:\n" .. ("    %s\n"):format(chalk.green(chalk.bold(getType(p3)))) .. "  Reporter configuration:\n" .. ("    %s"):format(chalk.green(chalk.bold(array.join(
		str.split(json.stringify(list, nil, 2), "\n"),
		"\n    "
	))))

	return validationError.new(formatted, v2, DOCUMENTATION_NOTE)
end

ReporterValidationErrors.createArrayReporterError = createArrayReporterError

function ReporterValidationErrors.validateReporters(p)
	return array.every(p, function(value, p2): boolean
		if boolean.toJSBoolean(array.isArray(value)) then
			validateArrayReporter(value, p2)
		elseif typeof(value) ~= "string" then
			error(createReporterError(p2, value))
		end

		return true
	end)
end

validateArrayReporter = function(list, p: number)
	local v2, v3 = table.unpack(list, 1, 2)

	if typeof(v2) ~= "Instance" or not v2:isA("ModuleScript") then
		error(createArrayReporterError(list, p, 0, v2, "ModuleScript", "Path"))
	elseif typeof(v3) ~= "table" then
		error(createArrayReporterError(list, p, 1, v3, "table", "Reporter Configuration"))
	end
end
return ReporterValidationErrors