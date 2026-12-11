local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local console = luaupolyfill.console

local promise = require(script.Parent.Parent:WaitForChild("promise"))

local Cli = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestconfig = require(script.Parent.Parent:WaitForChild("jest-config"))
local readConfigs = jestconfig.readConfigs

require(script.Parent.Parent:WaitForChild("jest-runtime"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))

local preRunMessage = jestutil.preRunMessage
local TestWatcher = require(script.Parent:WaitForChild("TestWatcher"))
local default = TestWatcher.default
local collectHandles = require(script.Parent:WaitForChild("collectHandles"))
local formatHandleErrors = collectHandles.formatHandleErrors
local getChangedFilesPromise = require(script.Parent:WaitForChild("getChangedFilesPromise"))
local default2 = getChangedFilesPromise.default
local getProjectNamesMissingWarning = require(script.Parent:WaitForChild("getProjectNamesMissingWarning"))
local default3 = getProjectNamesMissingWarning.default
local getSelectProjectsMessage = require(script.Parent:WaitForChild("getSelectProjectsMessage"))
local default4 = getSelectProjectsMessage.default
local createContext = require(script.Parent:WaitForChild("lib"):WaitForChild("createContext"))
local default5 = createContext.default

local logDebugMessages = require(script.Parent:WaitForChild("lib"):WaitForChild("logDebugMessages"))
local default6 = logDebugMessages.default
local pluralize = require(script.Parent:WaitForChild("pluralize"))
local default7 = pluralize.default
local runJest = require(script.Parent:WaitForChild("runJest"))
local default8 = runJest.default
require(script.Parent:WaitForChild("types"))

local Print = preRunMessage.print

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local nodeUtils = jestrobloxshared.nodeUtils
local process = nodeUtils.process
local exit = nodeUtils.exit

local _run10000
local runWithoutWatch

function Cli.runCLI(p, data, p2)
	return promise.resolve():andThen(function()
		local results = nil
		local v

		if boolean.toJSBoolean(data.json) or boolean.toJSBoolean(data.useStderr) then
			v = process.stderr
		else
			v = process.stdout
		end

		local expect = readConfigs(p, data, p2):expect()
		local globalConfig = expect.globalConfig
		local configs = expect.configs
		local hasDeprecationWarnings = expect.hasDeprecationWarnings

		if data.debug then
			default6(globalConfig, configs, v)
		end

		if data.showConfig then
			default6(globalConfig, configs, process.stdout)
			exit(0)
		end

		if boolean.toJSBoolean(data.selectProjects) then
			local v2 = default3(configs, {
				ignoreProjects = data.ignoreProjects,
				selectProjects = data.selectProjects
			})

			if boolean.toJSBoolean(v2) and v2 then
				v:write(v2)
			end

			v:write(default4(configs, {
				ignoreProjects = data.ignoreProjects,
				selectProjects = data.selectProjects
			}))
		end

		_run10000(globalConfig, configs, hasDeprecationWarnings, v, function(p3)
			results = p3
		end):expect()

		if data.watch or data.watchAll then
			return promise.new(function() end)
		end

		if not boolean.toJSBoolean(results) then
			error(err.new("AggregatedResult must be present after test run is complete"))
		end

		local openHandles = results.openHandles

		if openHandles ~= nil and #openHandles > 0 then
			local v2 = formatHandleErrors(openHandles, configs[1])

			local v3 = default7("open handle", #v2, "s")

			local v4 = chalk.red(("\nJest has detected the following %s potentially keeping Jest from exiting:\n\n"):format(v3)) .. array.join(v2, "\n\n")

			console.error(v4)
		end

		return { globalConfig = globalConfig, results = results }
	end)
end

local function buildContextsAndHasteMaps(p, _, _) -- 1 equivalent call inferred from this helper
	return promise.resolve():andThen(function()
		local mapped = array.map(p, function(p2, _)
			return promise.resolve(default5(p2, nil))
		end)

		return { contexts = promise.all(mapped):expect() }
	end)
end

_run10000 = function(globalConfig, configs, _: boolean, p, fn)
	return promise.resolve():andThen(function()
		local v = default2(globalConfig, configs)
		local v2

		if boolean.toJSBoolean(globalConfig.filter) and not globalConfig.skipFilter then
			local filter = require(globalConfig.filter)
			local v3

			if boolean.toJSBoolean(filter.setup) then
				v3 = promise.try(function()
					local v4, v5 = filter:setup():await()
					return if not v4 then v5 else nil
				end)
			else
				v3 = nil
			end

			v2 = promise.promisify(function(p2)
				if v3 ~= nil then
					local expect = v3:expect()

					if boolean.toJSBoolean(expect) then
						error(expect)
					end
				end

				return filter(p2)
			end)
		end

		local contexts = buildContextsAndHasteMaps(configs):expect().contexts -- inferred equivalent call

		runWithoutWatch(globalConfig, contexts, p, fn, v, v2):expect()
	end)
end

runWithoutWatch = function(globalConfig, contexts, outputStream, onComplete, changedFilesPromise, filter)
	return promise.resolve():andThen(function()
		local function startRun()
			return promise.resolve():andThen(function()
				if not globalConfig.listTests then
					Print(outputStream)
				end

				return default8({
					changedFilesPromise = changedFilesPromise,
					contexts = contexts,
					failedTestsCache = nil,
					filter = filter,
					globalConfig = globalConfig,
					onComplete = onComplete,
					outputStream = outputStream,
					startRun = startRun,
					testWatcher = default.new({ isWatchMode = false })
				})
			end)
		end

		return startRun()
	end)
end

return Cli