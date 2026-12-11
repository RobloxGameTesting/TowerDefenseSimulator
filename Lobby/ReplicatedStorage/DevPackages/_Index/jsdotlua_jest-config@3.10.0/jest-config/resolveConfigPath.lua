local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local str = luaupolyfill.String

local ResolveConfigPath = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local jestvalidate = require(script.Parent.Parent:WaitForChild("jest-validate"))
local validationError = jestvalidate.ValidationError
require(script.Parent.Parent:WaitForChild("jest-types"))

local constants = require(script.Parent:WaitForChild("constants"))
local JEST_CONFIG_BASE_NAME = constants.JEST_CONFIG_BASE_NAME
local JEST_CONFIG_EXT_ORDER = constants.JEST_CONFIG_EXT_ORDER

local utils = require(script.Parent:WaitForChild("utils"))
local bullet = utils.BULLET
local DOCUMENTATION_NOTE = utils.DOCUMENTATION_NOTE

local resolveConfigPathByTraversing

local makeResolutionErrorMessage
local makeMultipleConfigsWarning

local function isFile(moduleScript) -- 1 equivalent call inferred from this helper
	return typeof(moduleScript) == "Instance"
		and moduleScript:IsA("ModuleScript")
		and str.endsWith(moduleScript.Name, ".config")
end

local function getConfigFilename(p: string) -- 1 equivalent call inferred from this helper
	return JEST_CONFIG_BASE_NAME .. p
end

function ResolveConfigPath.default(value, p, flag: boolean?)
	if flag == nil then
		flag = false
	end

	local function resolvePath(p2, value2: string) -- 1 equivalent call inferred from this helper
		return p2[value2]
	end

	local v

	if typeof(value) == "string" then
		v = resolvePath(p, value) -- inferred equivalent call
	else
		v = value
	end

	if isFile(v) then -- inferred equivalent call
		return v
	end

	if v == nil then
		error(err.new("Can't find a root directory while resolving a config file path.\n" .. ("Provided path to resolve: %s\n"):format((tostring(value))) .. ("cwd: %s"):format((tostring(p)))))
	end

	return resolveConfigPathByTraversing(v, value, p, flag)
end

local function isJestConfigFile(moduleScript)
	return moduleScript:IsA("ModuleScript") and moduleScript.Name == JEST_CONFIG_BASE_NAME
end

resolveConfigPathByTraversing = function(instance, value, p, flag: boolean)
	if instance == nil or typeof(instance.GetChildren) ~= "function" then
		error(err.new(makeResolutionErrorMessage(value, p)))
	end

	local filtered = array.filter(instance:GetChildren(), function(p2)
		local success, result = pcall(isJestConfigFile, p2)
		return success and result
	end)

	if not flag and #filtered > 1 then
		error(validationError.new(makeMultipleConfigsWarning(filtered)))
	end

	if #filtered > 0 then
		return filtered[1]
	end

	if instance == game then
		error(err.new(makeResolutionErrorMessage(value, p)))
	end

	return resolveConfigPathByTraversing(instance.Parent, value, p, flag)
end

makeResolutionErrorMessage = function(p, p2)
	return "Could not find a config file based on provided values:\n" .. `path: "{p}"\n` .. `cwd: "{p2}"\n` .. "Config paths must be specified by either a direct path to a config script\n" .. "or a path to a directory. If directory is given, Jest will try to\n" .. `traverse directory tree up, until it finds one of those files in exact order: {array.join(array.map(JEST_CONFIG_EXT_ORDER, function(p3)
		return `"{getConfigFilename(p3)}"` -- inferred equivalent call
	end), " or ")}.`
end

local function extraIfPackageJson(_): string
	return ""
end

makeMultipleConfigsWarning = function(filtered)
	return
		`{bullet}{chalk.bold("Multiple configurations found")}`,
		array.join(array.concat(array.map(filtered, function(instance)
			return `    * {""}{instance:GetFullName()}`
		end), {
			"",
			"  Implicit config resolution does not allow multiple configuration files.",
			"  Either remove unused config files or select one explicitly with `--config`."
		}), "\n"),
		DOCUMENTATION_NOTE
end

return ResolveConfigPath