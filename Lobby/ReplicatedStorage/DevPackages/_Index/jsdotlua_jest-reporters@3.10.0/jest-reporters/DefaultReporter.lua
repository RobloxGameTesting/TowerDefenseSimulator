local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local set = luaupolyfill.Set
local setTimeout = luaupolyfill.setTimeout

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local jestconsole = require(script.Parent.Parent:WaitForChild("jest-console"))
local getConsoleOutput = jestconsole.getConsoleOutput

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestmessageutil = require(script.Parent.Parent:WaitForChild("jest-message-util"))
local formatStackTrace = jestmessageutil.formatStackTrace
local indentAllLines = jestmessageutil.indentAllLines
local separateMessageFromStack = jestmessageutil.separateMessageFromStack

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local clearLine = jestutil.clearLine

local BaseReporter = require(script.Parent:WaitForChild("BaseReporter"))
local default = BaseReporter.default
local Status = require(script.Parent:WaitForChild("Status"))
local default2 = Status.default

local getResultHeader = require(script.Parent:WaitForChild("getResultHeader"))
local default3 = getResultHeader.default
local getSnapshotStatus = require(script.Parent:WaitForChild("getSnapshotStatus"))
local default4 = getSnapshotStatus.default

require(script.Parent:WaitForChild("types"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local writeable = jestrobloxshared.Writeable

local bold = chalk.bold("● ")

local object = setmetatable({}, { __index = default })
object.__index = object

object.filename = "DefaultReporter"

function object.new(globalConfig, data)
	local object2 = setmetatable(default.new(data), object)

	object2._isInteractive = jestutil.isInteractive

	if data ~= nil and data.env.IS_INTERACTIVE ~= nil then
		object2._isInteractive = boolean.toJSBoolean(data.env.IS_INTERACTIVE)
	end

	local function defaultWrite() -- 2 equivalent calls inferred from this helper
		local v = writeable.new()

		return function(_, p: string)
			v:write(p)
		end
	end

	local v

	if data and data.stdout then
		v = data.stdout.write
	else
		v = defaultWrite() -- inferred equivalent call
	end

	local v2

	if data and data.stderr then
		v2 = data.stderr.write
	else
		v2 = defaultWrite() -- inferred equivalent call
	end

	object2._globalConfig = globalConfig
	object2._clear = ""
	function object2:_out(p: string)
		v(object2._process.stdout, p)
	end
	function object2:_err(p: string)
		v2(object2._process.stderr, p)
	end
	object2._status = default2.new()
	object2._bufferedOutput = set.new()
	object2:__wrapStdio(object2._process.stdout)
	object2:__wrapStdio(object2._process.stderr)
	object2._status:onChange(function()
		object2:__clearStatus()
		object2:__printStatus()
	end)

	return object2
end

function object:__wrapStdio(p)
	local write = p.write

	local v = {}
	local v2 = nil
	local function flushBufferedOutput()
		local joined = array.join(v, "")
		v = {}

		self:__clearStatus()

		if boolean.toJSBoolean(joined) then
			write(p, joined)
		end

		self:__printStatus()
		self._bufferedOutput:delete(flushBufferedOutput)
	end

	self._bufferedOutput:add(flushBufferedOutput)

	local function debouncedFlush()
		if p == self._process.stderr then
			flushBufferedOutput()
		elseif not boolean.toJSBoolean(v2) then
			v2 = setTimeout(function()
				flushBufferedOutput()
				v2 = nil
			end, 100)
		end
	end

	function p:write(p2: string): boolean
		table.insert(v, p2)
		debouncedFlush()
		return true
	end
end

function object:forceFlushBufferedOutput()
	set.forEach(self._bufferedOutput, function(callback)
		callback()
	end)
end

function object:__clearStatus()
	if self._isInteractive then
		if self._globalConfig.useStderr then
			self:_err(self._clear)
		else
			self:_out(self._clear)
		end
	end
end

function object:__printStatus()
	local v = self._status:get()
	local content = v.content
	self._clear = v.clear

	if self._isInteractive then
		if self._globalConfig.useStderr then
			self:_err(content)
		else
			self:_out(content)
		end
	end
end

function object:onRunStart(p, p2)
	self._status:runStarted(p, p2)
end

function object:onTestStart(p)
	self._status:testStarted(p.path, p.context.config)
end

function object:onTestCaseResult(p, p2)
	self._status:addTestCaseResult(p, p2)
end

function object:onRunComplete()
	self:forceFlushBufferedOutput()
	self._status:runFinished()
	self._process.stdout.write = self._out
	self._process.stderr.write = self._err
	clearLine(self._process.stderr)
end

function object:onTestResult(p, p2, p3)
	self:testFinished(p.context.config, p2, p3)

	if not p2.skipped then
		self:printTestFileHeader(p2.testFilePath, p.context.config, p2)
		self:printTestFileFailureMessage(p2.testFilePath, p.context.config, p2)
	end

	self:forceFlushBufferedOutput()
end

function object:testFinished(p, p2, p3)
	self._status:testFinished(p, p2, p3)
end

function object:printTestFileHeader(p, p2, p3)
	array.forEach(p3.testResults, function(p4)
		local retryReasons = p4.retryReasons

		if retryReasons and #retryReasons > 0 then
			self:log(("%s %s"):format(
				tostring(chalk.reset.inverse.bold:yellow(" LOGGING RETRY ERRORS ")),
				chalk.bold(p4.fullName)
			))

			array.forEach(retryReasons, function(p5, p6: number)
				local v = separateMessageFromStack(p5)
				local message = v.message
				local stack = v.stack

				local v2 = boolean.toJSBoolean(self._globalConfig.noStackTrace) and ""
					or chalk.dim(formatStackTrace(stack, p2, self._globalConfig, p))
				local v3 = indentAllLines(message)
				self:log(("%s\n"):format((tostring(chalk.reset.inverse.bold:blueBright((" RETRY %s "):format((tostring(p6 + 1))))))))

				self:log(("%s\n%s\n"):format(tostring(v3), (tostring(v2))))
			end)
		end
	end)
	self:log(default3(p3, self._globalConfig, p2))

	if p3.console ~= nil then
		self:log("  " .. bold .. "Console\n\n" .. getConsoleOutput(p3.console, p2, self._globalConfig))
	end
end

function object:printTestFileFailureMessage(_, _, p)
	if boolean.toJSBoolean(p.failureMessage) then
		self:log(p.failureMessage)
	end

	local v = self._globalConfig.updateSnapshot == "all"
	local v2 = default4(p.snapshot, v)
	array.forEach(v2, self.log, self)
end

return { default = object }