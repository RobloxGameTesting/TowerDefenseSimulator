local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local map = luaupolyfill.Map
local object = luaupolyfill.Object

local promise = require(script.Parent:WaitForChild("promise"))

local chalk = require(script.Parent:WaitForChild("chalk"))

require(script.Parent:WaitForChild("jest-types"))

local constants = require(script:WaitForChild("constants"))
local normalize = require(script:WaitForChild("normalize"))
local default = normalize.default
local readConfigFileAndSetRootDir = require(script:WaitForChild("readConfigFileAndSetRootDir"))
local default2 = readConfigFileAndSetRootDir.default
local resolveConfigPath = require(script:WaitForChild("resolveConfigPath"))
local default3 = resolveConfigPath.default
local utils = require(script:WaitForChild("utils"))
local isJSONString = utils.isJSONString

local utils2 = require(script:WaitForChild("utils"))
local JestConfig = {}

JestConfig.isJSONString = utils2.isJSONString
local normalize2 = require(script:WaitForChild("normalize"))
JestConfig.normalize = normalize2.default

local Defaults = require(script:WaitForChild("Defaults"))
JestConfig.defaults = Defaults.default

JestConfig.constants = constants

local jestrobloxshared = require(script.Parent:WaitForChild("jest-roblox-shared"))
local json = jestrobloxshared.nodeUtils.JSON

local groupOptions

local function readConfig(p, p2, value, flag: boolean?, _, p3, flag2: boolean?)
	local v = p3 == nil and 1e999 or p3

	if flag2 == nil then
		flag2 = false
	end

	return promise.resolve():andThen(function()
		local v2 = nil
		local configPath = nil

		if typeof(value) == "Instance" or typeof(value) == "string" then
			if isJSONString(p2.config) then
				local parsed = nil

				if not pcall(function()
					parsed = json.parse(p2.config)
				end) then
					error(err.new("There was an error while parsing the `--config` argument as a JSON string."))
				end

				parsed.rootDir = boolean.toJSBoolean(parsed.rootDir) and parsed.rootDir or value
				v2 = parsed
			else
				if flag or typeof(p2.config) ~= "string" then
					configPath = default3(value, p, flag2)
				else
					configPath = default3(p2.config, p, flag2)
				end

				v2 = default2(configPath):expect()
			end
		else
			error(err.new("Jest: configuration as an object not supported yet"))
		end

		local expect = default(v2, p2, configPath, v):expect()
		local options = expect.options
		local hasDeprecationWarnings = expect.hasDeprecationWarnings

		local v3 = groupOptions(options)
		return {
			configPath = configPath,
			globalConfig = v3.globalConfig,
			hasDeprecationWarnings = hasDeprecationWarnings,
			projectConfig = v3.projectConfig
		}
	end)
end

JestConfig.readConfig = readConfig

groupOptions = function(data)
	return {
		globalConfig = object.freeze({
			bail = data.bail,
			changedSince = data.changedSince,
			expand = data.expand,
			filter = data.filter,
			json = data.json,
			listTests = data.listTests,
			maxConcurrency = data.maxConcurrency,
			maxWorkers = data.maxWorkers,
			noStackTrace = data.noStackTrace,
			nonFlagArgs = data.nonFlagArgs,
			outputFile = data.outputFile,
			passWithNoTests = data.passWithNoTests,
			projects = data.projects,
			rootDir = data.rootDir,
			runTestsByPath = data.runTestsByPath,
			silent = data.silent,
			skipFilter = data.skipFilter,
			snapshotFormat = data.snapshotFormat,
			testFailureExitCode = data.testFailureExitCode,
			testNamePattern = data.testNamePattern,
			testPathPattern = data.testPathPattern,
			testTimeout = data.testTimeout,
			updateSnapshot = data.updateSnapshot,
			verbose = data.verbose
		}),
		projectConfig = object.freeze({
			automock = data.automock,
			clearMocks = data.clearMocks,
			displayName = data.displayName,
			id = data.id,
			injectGlobals = data.injectGlobals,
			oldFunctionSpying = data.oldFunctionSpying,
			resetMocks = data.resetMocks,
			resetModules = data.resetModules,
			restoreMocks = data.restoreMocks,
			rootDir = data.rootDir,
			roots = data.roots,
			runner = data.runner,
			runtime = data.runtime,
			sandboxInjectedGlobals = data.sandboxInjectedGlobals,
			setupFiles = data.setupFiles,
			setupFilesAfterEnv = data.setupFilesAfterEnv,
			slowTestThreshold = data.slowTestThreshold,
			snapshotFormat = data.snapshotFormat,
			snapshotSerializers = data.snapshotSerializers,
			testEnvironment = data.testEnvironment,
			testEnvironmentOptions = data.testEnvironmentOptions,
			testLocationInResults = data.testLocationInResults,
			testMatch = data.testMatch,
			testPathIgnorePatterns = data.testPathIgnorePatterns,
			testRegex = data.testRegex,
			timers = data.timers
		})
	}
end

local function ensureNoDuplicateConfigs(items, list)
	if #list <= 1 then
		return
	end

	local v = map.new()

	for _, item in items do
		local configPath = item.configPath

		if v:has(configPath) then
			local formatted = ("Whoops! Two projects resolved to the same config path: %s:\n\n  Project 1: %s\n  Project 2: %s\n\nThis usually means that your %s config includes a directory that doesn't have any configuration recognizable by Jest. Please fix it.\n"):format(
				chalk.bold((tostring(configPath))),
				chalk.bold((tostring(list[array.findIndex(items, function(p): boolean
					return p == item
				end)]))),
				tostring(chalk.bold((tostring(list[array.findIndex(items, function(p): boolean
					return p == v:get(configPath)
				end)])))),
				(tostring(chalk.bold("\"projects\"")))
			)

			error(err.new(formatted))
		end

		if configPath ~= nil then
			v:set(configPath, item)
		end
	end
end

function JestConfig.readConfigs(p, p2, list)
	return promise.resolve():andThen(function()
		local v = list
		local configPath, v2, globalConfig, configs

		if #list == 1 then
			local v3 = p
			local v4 = p2
			local v5 = v[1]
			local v6 = nil
			local v7 = nil
			local v8 = v6 == nil and 1e999 or v6

			if v7 == nil then
				v7 = false
			end

			local v9 = nil
			local expect = promise.resolve():andThen(function()
				local v10 = nil
				local configPath2 = nil

				if typeof(v5) == "Instance" or typeof(v5) == "string" then
					if isJSONString(v4.config) then
						local parsed = nil

						if not pcall(function()
							parsed = json.parse(v4.config)
						end) then
							error(err.new("There was an error while parsing the `--config` argument as a JSON string."))
						end

						parsed.rootDir = boolean.toJSBoolean(parsed.rootDir) and parsed.rootDir or v5
						v10 = parsed
					else
						if v9 or typeof(v4.config) ~= "string" then
							configPath2 = default3(v5, v3, v7)
						else
							configPath2 = default3(v4.config, v3, v7)
						end

						v10 = default2(configPath2):expect()
					end
				else
					error(err.new("Jest: configuration as an object not supported yet"))
				end

				local expect = default(v10, v4, configPath2, v8):expect()
				local options = expect.options
				local hasDeprecationWarnings = expect.hasDeprecationWarnings

				local v11 = groupOptions(options)
				return {
					configPath = configPath2,
					globalConfig = v11.globalConfig,
					hasDeprecationWarnings = hasDeprecationWarnings,
					projectConfig = v11.projectConfig
				}
			end):expect()
			configPath = expect.configPath
			v2 = expect.hasDeprecationWarnings
			globalConfig = expect.globalConfig
			configs = { expect.projectConfig }

			if boolean.toJSBoolean(globalConfig.projects ~= nil and #globalConfig.projects or nil) then
				v = globalConfig.projects
			end
		else
			configs = {}
			configPath = nil
		end

		if #v > 0 then
			local v3 = p
			local v4 = v[1] == v3
			local expect = promise.all(array.map(array.filter(v, function(instance)
				return (typeof(instance) ~= "Instance" or #instance:GetChildren() ~= 0 or instance:isA("ModuleScript"))
					and true
					or false
			end), function(p3, p4)
				local v5 = p4 ~= 1 or #v ~= 1 or not v4
				local v6

				if configPath == nil then
					v6 = v3
				else
					v6 = configPath.Parent
				end

				return readConfig(p, p2, p3, v5, v6, p4, v4)
			end)):expect()
			ensureNoDuplicateConfigs(expect, v)
			configs = array.map(expect, function(p3)
				return p3.projectConfig
			end)

			v2 = v2 or array.some(expect, function(p3)
				local hasDeprecationWarnings = p3.hasDeprecationWarnings
				return boolean.toJSBoolean(hasDeprecationWarnings)
			end)

			if not boolean.toJSBoolean(globalConfig) then
				globalConfig = expect[1].globalConfig
			end
		end

		if not (boolean.toJSBoolean(globalConfig) and boolean.toJSBoolean(#configs)) then
			error(err.new("jest: No configuration found for any project."))
		end

		return {
			configs = configs,
			globalConfig = globalConfig,
			hasDeprecationWarnings = boolean.toJSBoolean(v2)
		}
	end)
end

local v = groupOptions(JestConfig.defaults)
JestConfig.globalDefaults = v.globalConfig
JestConfig.projectDefaults = v.projectConfig

return JestConfig