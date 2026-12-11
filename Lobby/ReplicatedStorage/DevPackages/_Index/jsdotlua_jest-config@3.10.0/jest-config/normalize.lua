local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local object = luaupolyfill.Object
local console = luaupolyfill.console

local promise = require(script.Parent.Parent:WaitForChild("promise"))

local showTestPathPatternError

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local process = jestrobloxshared.nodeUtils.process
local getRelativePath = jestrobloxshared.getRelativePath

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local function replacePathSepForRegex(p)
	return p
end

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local clearLine = jestutil.clearLine

local function replacePathSepForGlob(p)
	return p
end

local jestvalidate = require(script.Parent.Parent:WaitForChild("jest-validate"))
local validationError = jestvalidate.ValidationError

local Defaults = require(script.Parent:WaitForChild("Defaults"))
local default = Defaults.default

local color = require(script.Parent:WaitForChild("color"))
local getDisplayNameColor = color.getDisplayNameColor

local getMaxWorkers = require(script.Parent:WaitForChild("getMaxWorkers"))
local default2 = getMaxWorkers.default

local setFromArgv = require(script.Parent:WaitForChild("setFromArgv"))
local default3 = setFromArgv.default
local utils = require(script.Parent:WaitForChild("utils"))
local bullet = utils.BULLET
local DOCUMENTATION_NOTE = utils.DOCUMENTATION_NOTE

local validatePattern = require(script.Parent:WaitForChild("validatePattern"))
local default4 = validatePattern.default

local formatted = ("%sValidation Error"):format(bullet)

local function createConfigError(p: string)
	return validationError.new(formatted, p, DOCUMENTATION_NOTE)
end

local function verifyDirectoryExists(instance, p: string) -- 2 equivalent calls inferred from this helper
	if typeof(instance) ~= "Instance" then
		error(createConfigError(("  Directory %s in the %s option was not found."):format(
			chalk.bold((tostring(instance))),
			chalk.bold(p)
		)))
	end
end

local function normalizePreprocessor(p)
	return p
end

local function normalizeMissingOptions(rootDir, _, _: number) -- 1 equivalent call inferred from this helper
	if not boolean.toJSBoolean(rootDir.id) then
		rootDir.id = getRelativePath(rootDir.rootDir, nil)
	end

	if rootDir.setupFiles == nil then
		rootDir.setupFiles = {}
	end

	return rootDir
end

local function normalizeRootDir(p)
	if not boolean.toJSBoolean(p.rootDir) then
		error(createConfigError(("  Configuration option %s must be specified."):format(chalk.bold("rootDir"))))
	end

	verifyDirectoryExists(p.rootDir, "rootDir") -- inferred equivalent call

	return object.assign({}, p, { rootDir = p.rootDir })
end

local function normalizeReporters(p)
	return p
end

local function buildTestPathPattern(data)
	local joined = {}

	if data._ ~= nil then
		joined = array.concat(joined, data._)
	end

	if data.testPathPattern ~= nil then
		joined = array.concat(joined, data.testPathPattern)
	end

	local function replacePosixSep(p)
		return (tostring(p))
	end

	local joined2 = array.join(array.map(joined, replacePosixSep), "|")

	if default4(joined2) then
		return joined2
	end

	showTestPathPatternError(joined2)
	return ""
end

showTestPathPatternError = function(joined: string)
	clearLine(process.stdout)

	console.log(chalk.red(("  Invalid testPattern %s supplied. "):format((tostring(joined))) .. "Running all tests instead."))
end

local function normalize(p, data, p2, p3: number?)
	local _ = p3 == nil and 1e999 or p3
	return promise.resolve():andThen(function()
		local rootDir = normalizeRootDir(default3(p, data))

		rootDir.testEnvironment = normalizeMissingOptions(rootDir).testEnvironment or default.testEnvironment -- inferred equivalent call

		if rootDir.roots == nil and rootDir.testPathDirs ~= nil then
			rootDir.roots = rootDir.testPathDirs
			rootDir.testPathDirs = nil
		end

		if rootDir.roots == nil then
			rootDir.roots = { rootDir.rootDir }
		end

		local options = object.assign({}, default)

		local keys = object.keys(rootDir)

		array.reduce(keys, function(p4, p5: string)
			if p5 == "resolver" then
				return p4
			end

			local v = rootDir

			local v2 = nil

			if p5 == "setupFiles" or p5 == "setupFilesAfterEnv" or p5 == "snapshotSerializers" then
				local v3 = v[p5]

				if v3 ~= nil then
					v2 = array.map(v3, function(p6)
						if p6 == "<rootDir>" then
							return rootDir.rootDir
						end

						return p6
					end)
				end
			elseif p5 == "modulePaths" or p5 == "roots" then
				local v3 = v[p5]

				if v3 ~= nil then
					v2 = array.map(v3, function(p6)
						if p6 == "<rootDir>" then
							return rootDir.rootDir
						end

						return p6
					end)
				end
			elseif p5 == "testPathIgnorePatterns" then
				v2 = v.testPathIgnorePatterns
			elseif p5 == "projects" then
				v2 = array.reduce(array.map(boolean.toJSBoolean(v.projects) and v.projects or {}, function(p6)
					return p6
				end), function(p6, p7)
					local v3 = {}

					return array.concat(p6, not (#v3 > 0) and { p7 } or v3)
				end, {})
			elseif p5 == "moduleDirectories" or p5 == "testMatch" then
				v2 = v[p5]

				if v2 ~= nil and array.isArray(v2) then
					v2 = array.map(v2, replacePathSepForGlob)
				end
			elseif p5 == "testRegex" then
				local testRegex = v.testRegex
				v2 = (testRegex == nil or not boolean.toJSBoolean(testRegex)) and {}
					or array.map(not array.isArray(testRegex) and { testRegex } or testRegex, replacePathSepForRegex)
			elseif p5 == "bail" then
				local bail = v.bail

				if typeof(bail) == "boolean" then
					v2 = bail and 1 or 0
				elseif typeof(bail) == "string" then
					table.insert(data._, bail)
					v2 = 1
				else
					v2 = v.bail
				end
			elseif p5 == "displayName" then
				local name2 = v.displayName

				if typeof(name2) == "table" then
					local name = name2.name
					local color2 = name2.color

					if
						not boolean.toJSBoolean(name)
						or not boolean.toJSBoolean(color2)
						or typeof(name) ~= "string"
						or typeof(color2) ~= "string"
					then
						local v3 = ("  Option \"%s\" must be of type:\n\n"):format(chalk.bold("displayName")) .. "  {\n    name: string;\n    color: string;\n  }\n"
						error(createConfigError(v3))
					end

					v2 = v.displayName
				else
					v2 = {
						color = getDisplayNameColor(rootDir.runner),
						name = name2
					}
				end
			elseif p5 == "testTimeout" then
				if v.testTimeout < 0 then
					error(createConfigError(("  Option \"%s\" must be a natural number."):format(chalk.bold("testTimeout"))))
				end

				v2 = v.testTimeout
			elseif
				p5 == "automock"
				or p5 == "cache"
				or p5 == "changedSince"
				or p5 == "changedFilesWithAncestor"
				or p5 == "clearMocks"
				or p5 == "collectCoverage"
				or p5 == "coverageProvider"
				or p5 == "coverageReporters"
				or p5 == "coverageThreshold"
				or p5 == "detectLeaks"
				or p5 == "detectOpenHandles"
				or p5 == "errorOnDeprecated"
				or p5 == "expand"
				or p5 == "extensionsToTreatAsEsm"
				or p5 == "extraGlobals"
				or p5 == "globals"
				or p5 == "findRelatedTests"
				or p5 == "forceCoverageMatch"
				or p5 == "forceExit"
				or p5 == "injectGlobals"
				or p5 == "lastCommit"
				or p5 == "listTests"
				or p5 == "logHeapUsage"
				or p5 == "maxConcurrency"
				or p5 == "id"
				or p5 == "noStackTrace"
				or p5 == "notify"
				or p5 == "notifyMode"
				or p5 == "onlyChanged"
				or p5 == "onlyFailures"
				or p5 == "outputFile"
				or p5 == "oldFunctionSpying"
				or p5 == "passWithNoTests"
				or p5 == "replname"
				or p5 == "reporters"
				or p5 == "resetMocks"
				or p5 == "resetModules"
				or p5 == "restoreMocks"
				or p5 == "rootDir"
				or p5 == "runTestsByPath"
				or p5 == "silent"
				or p5 == "skipFilter"
				or p5 == "skipNodeResolution"
				or p5 == "slowTestThreshold"
				or p5 == "snapshotFormat"
				or p5 == "testEnvironment"
				or p5 == "testEnvironmentOptions"
				or p5 == "testFailureExitCode"
				or p5 == "testLocationInResults"
				or p5 == "testNamePattern"
				or p5 == "testURL"
				or p5 == "timers"
				or p5 == "useStderr"
				or p5 == "verbose"
				or p5 == "watch"
				or p5 == "watchAll"
				or p5 == "watchman"
			then
				v2 = v[p5]
			end

			p4[p5] = v2
			return p4
		end, options)

		array.forEach(options.roots, function(instance, p4)
			verifyDirectoryExists(instance, ("roots[%s]"):format((tostring(p4)))) -- inferred equivalent call
		end)

		options.testPathPattern = buildTestPathPattern(data)
		options.json = boolean.toJSBoolean(data.json)
		options.testFailureExitCode = tonumber(options.testFailureExitCode, 10) or 0

		options.updateSnapshot = boolean.toJSBoolean(data.ci) and not data.updateSnapshot and "none"
			or data.updateSnapshot and "all"
			or "new"

		options.maxConcurrency = tonumber(options.maxConcurrency, 10) or 0
		options.maxWorkers = default2(data, rootDir)

		if #options.testRegex > 0 and rootDir.testMatch ~= nil then
			error(createConfigError(("  Configuration options %s and"):format(chalk.bold("testMatch")) .. (" %s cannot be used together."):format(chalk.bold("testRegex"))))
		end

		if #options.testRegex > 0 and rootDir.testMatch == nil then
			options.testMatch = {}
		end

		if not boolean.toJSBoolean(options.projects) then
			options.projects = {}
		end

		return { hasDeprecationWarnings = false, options = options }
	end)
end

return { default = normalize }