local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local console = luaupolyfill.console
local setTimeout = luaupolyfill.setTimeout
local err = luaupolyfill.Error

local promise = require(script.Parent.Parent:WaitForChild("promise"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local getRelativePath = jestrobloxshared.getRelativePath
local jestrobloxshared2 = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local dataModelService = jestrobloxshared2.getDataModelService("CoreScriptSyncService")

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local jestconsole = require(script.Parent.Parent:WaitForChild("jest-console"))
local bufferedConsole = jestconsole.BufferedConsole

local customConsole = jestconsole.CustomConsole

local nullConsole = jestconsole.NullConsole

local getConsoleOutput = jestconsole.getConsoleOutput
require(script.Parent.Parent:WaitForChild("jest-environment"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local errorWithStack = jestutil.ErrorWithStack

local setGlobal = jestutil.setGlobal
require(script.Parent:WaitForChild("types"))

local jestrobloxshared3 = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local writeable = jestrobloxshared3.Writeable

local function freezeConsole(p, _)
	local function fakeConsolePush(_, _, p2)
		errorWithStack.new(
			("%s\nAttempted to log \"%s\"."):format(
				chalk.red(("%s Did you forget to wait for something async in your test?"):format(chalk.bold("Cannot log after tests are done."))),
				p2
			),
			fakeConsolePush
		)
	end
	p._log = fakeConsolePush
end

local function runTestInternal(testPath, p, data, _, _, p2, p3) -- 1 equivalent call inferred from this helper
	return promise.resolve():andThen(function()
		local testEnvironment = data.testEnvironment
		local module

		if type(testEnvironment) == "string" then
			if _G.LUA_ENV == nil or _G.LUA_ENV == "roblox" then
				local src = script.Parent
					and script.Parent.Parent
					and script.Parent.Parent.Parent
					and script.Parent.Parent.Parent:FindFirstChild(testEnvironment, true)

				if src and src.ClassName == "Folder" then
					src = src:FindFirstChild("src")
				end

				if src == nil then
					error(err.new(`unable to find environment '{testEnvironment}'`))
				end

				module = require(src)
			else
				module = require(testEnvironment)
			end
		else
			module = require(testEnvironment)
		end

		local jestcircus = require(script.Parent.Parent:WaitForChild("jest-circus"))
		local runner = jestcircus.runner

		local jestruntime = require(script.Parent.Parent:WaitForChild("jest-runtime"))

		local v = writeable.new()

		local function consoleFormatter(p4, p5)
			return getConsoleOutput(bufferedConsole.write({}, p4, p5, 4), data, p)
		end

		local console2

		if p.silent then
			console2 = nullConsole.new(v, v, consoleFormatter)
		elseif p.verbose then
			console2 = customConsole.new(v, v, consoleFormatter)
		else
			console2 = bufferedConsole.new()
		end

		local v2 = module.new(data, { console = console2, testPath = testPath })

		if typeof(v2.getVmContext) ~= "function" then
			console.error(("Test environment found at \"%s\" does not export a \"getVmContext\" method, which is mandatory from Jest 27. This method is a replacement for \"runScript\"."):format((tostring(testEnvironment))))

			error(1)
		end

		setGlobal(v2.global, "console", console2)

		local v3 = jestruntime.new(data, p3)

		local unixTimestampMillis = DateTime.now().UnixTimestampMillis

		for _, setupFile in data.setupFiles do
			v3:requireModule(setupFile)
		end

		local success, result = pcall(function()
			v2:setup():expect()
			local v4 = nil

			local success, result = pcall(function()
				v4 = runner(p, data, v2, v3, testPath, p2):expect()
			end)

			if not success then
				local _stack = result.stack
			end

			if not success then
				error(result)
			end

			local function fakeConsolePush(_, _, p4)
				errorWithStack.new(
					("%s\nAttempted to log \"%s\"."):format(
						chalk.red(("%s Did you forget to wait for something async in your test?"):format(chalk.bold("Cannot log after tests are done."))),
						p4
					),
					fakeConsolePush
				)
			end
			console2._log = fakeConsolePush

			local v5 = v4.numPassingTests + v4.numFailingTests + v4.numPendingTests + v4.numTodoTests

			local unixTimestampMillis2 = DateTime.now().UnixTimestampMillis
			local runtime = unixTimestampMillis2 - unixTimestampMillis
			v4.perfStats = {
				["end"] = unixTimestampMillis2,
				runtime = runtime,
				slow = runtime / 1000 > data.slowTestThreshold,
				start = unixTimestampMillis
			}

			if dataModelService then
				v4.testFilePath = dataModelService:GetScriptFilePath(testPath)
			else
				v4.testFilePath = getRelativePath(testPath, data.rootDir)
			end

			v4.console = console2:getBuffer()
			v4.skipped = v5 == v4.numPendingTests
			v4.displayName = data.displayName

			return promise.new(function(callback)
				setTimeout(function()
					return callback({ leakDetector = nil, result = v4 })
				end)
			end)
		end)

		v3:teardown()
		v2:teardown():expect()

		if not success then
			error(result)
		end

		return result
	end)
end

local function runTest(p, p2, data, p3, p4, p5, p6)
	return promise.resolve():andThen(function()
		local expect = runTestInternal(p, p2, data, nil, nil, p5, p6):expect() -- inferred equivalent call
		local leakDetector = expect.leakDetector
		local result = expect.result

		if leakDetector == nil then
			result.leaks = false

			return result
		end

		promise.new(function(p7)
			return setTimeout(p7, 100)
		end):expect()

		result.leaks = leakDetector:isLeaking():expect()
		return result
	end)
end

return { default = runTest }