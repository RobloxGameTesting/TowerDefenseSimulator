local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local formatTime = jestutil.formatTime
local icons = jestutil.ICONS

local DefaultReporter = require(script.Parent:WaitForChild("DefaultReporter"))
local default = DefaultReporter.default

require(script.Parent:WaitForChild("types"))

require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

local object = setmetatable({}, { __index = default })
object.__index = object
object.filename = "VerboseReporter"

local function round(duration: number) -- 1 equivalent call inferred from this helper
	return math.floor(duration * 1 + 0.5) / 1
end

function object.new(globalConfig)
	local self = setmetatable(default.new(globalConfig), object)
	self._globalConfig = globalConfig
	return self
end

function object.__wrapStdio(object2, p)
	local write = p.write
	function p.write(_, p2: string): boolean
		object2:__clearStatus()
		write(p, p2)
		object2:__printStatus()
		return true
	end
end

function object.filterTestResults(p)
	return array.filter(p, function(p2): boolean
		return p2.status ~= "pending"
	end)
end

function object.groupTestsBySuites(p)
	local v = { suites = {}, tests = {}, title = "" }

	array.forEach(p, function(p2)
		local v2 = v

		for _, ancestorTitle in ipairs(p2.ancestorTitles) do
			local v3 = array.find(v2.suites, function(p3): boolean
				return p3.title == ancestorTitle
			end)

			if v3 == nil then
				v3 = { suites = {}, tests = {}, title = ancestorTitle }
				table.insert(v2.suites, v3)
			end

			v2 = v3
		end

		table.insert(v2.tests, p2)
	end)

	return v
end

function object:onTestResult(p, data, p2)
	default.testFinished(self, p.context.config, data, p2)

	if not boolean.toJSBoolean(data.skipped) then
		self:printTestFileHeader(data.testFilePath, p.context.config, data)

		if not (boolean.toJSBoolean(data.testExecError) or boolean.toJSBoolean(data.skipped)) then
			self:_logTestResults(data.testResults)
		end

		self:printTestFileFailureMessage(data.testFilePath, p.context.config, data)
	end

	default.forceFlushBufferedOutput(self)
end

function object:_logTestResults(p)
	self:_logSuite(object.groupTestsBySuites(p), 0)
	self:_logLine()
end

function object:_logSuite(data, p: number)
	if boolean.toJSBoolean(data.title) then
		self:_logLine(data.title, p)
	end

	self:_logTests(data.tests, p + 1)
	array.forEach(data.suites, function(p2)
		self:_logSuite(p2, p + 1)
	end)
end

function object:_getIcon(p: string)
	if p == "failed" then
		return chalk.red(icons.failed)
	elseif p == "pending" then
		return chalk.yellow(icons.pending)
	elseif p == "todo" then
		return chalk.magenta(icons.todo)
	end

	return chalk.green(icons.success)
end

function object:_logTest(data, p: number)
	local icon = self:_getIcon(data.status)
	local v = data.duration == nil and "" or (" (%s)"):format((tostring(formatTime(round(data.duration))))) -- inferred equivalent call
	self:_logLine(icon .. " " .. chalk.dim(data.title .. v), p)
end

function object:_logTests(p, p2: number)
	if boolean.toJSBoolean(self._globalConfig.expand) then
		array.forEach(p, function(p3)
			return self:_logTest(p3, p2)
		end)
		return
	end

	local reduced = array.reduce(p, function(p3, p4)
		if p4.status == "pending" then
			table.insert(p3.pending, p4)
			return p3
		end

		if p4.status == "todo" then
			table.insert(p3.todo, p4)
			return p3
		end

		self:_logTest(p4, p2)

		return p3
	end, { pending = {}, todo = {} })

	if #reduced.pending > 0 then
		array.forEach(reduced.pending, self:_logTodoOrPendingTest(p2))
	end

	if #reduced.todo > 0 then
		array.forEach(reduced.todo, self:_logTodoOrPendingTest(p2))
	end
end

function object:_logTodoOrPendingTest(p: number)
	return function(p2)
		local v = p2.status == "pending" and "skipped" or p2.status
		self:_logLine(("%s %s"):format(self:_getIcon(p2.status), (chalk.dim(("%s %s"):format(v, p2.title)))), p)
	end
end

function object:_logLine(value: string?, p: number?)
	self:log(("  "):rep(boolean.toJSBoolean(p) and p or 0) .. (value or ""))
end

return { default = object }