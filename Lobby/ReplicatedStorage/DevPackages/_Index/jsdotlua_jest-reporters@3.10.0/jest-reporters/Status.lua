local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local str = luaupolyfill.String
local setTimeout = luaupolyfill.setTimeout
local setInterval = luaupolyfill.setInterval
local clearInterval = luaupolyfill.clearInterval

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local len = utf8.len

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent:WaitForChild("types"))

local utils = require(script.Parent:WaitForChild("utils"))
local getSummary = utils.getSummary
local printDisplayName = utils.printDisplayName
local trimAndFormatPath = utils.trimAndFormatPath
local wrapAnsiString = utils.wrapAnsiString

local v = chalk.reset(chalk.inverse(chalk.yellow(chalk.bold(" RUNS ")))) .. " "

local class = {}
class.__index = class

function class.new()
	local self = setmetatable({}, class)
	self._array = {}
	return self
end

function class:add(testPath, config)
	local index = array.indexOf(self._array, nil)
	local v2 = { config = config, testPath = testPath }

	if index == -1 then
		table.insert(self._array, v2)
	else
		self._array[index] = v2
	end
end

function class:delete(p)
	local v2 = array.find(self._array, function(p2): boolean
		return p2 ~= nil and p2.testPath == p
	end)

	self._array[array.indexOf(self._array, boolean.toJSBoolean(v2) and v2 or nil)] = nil
end

function class:get()
	return self._array
end

local class2 = {}
class2.__index = class2

function class2.new()
	local self = setmetatable({}, class2)
	self._cache = nil
	self._currentTests = class.new()
	self._currentTestCases = {}
	self._done = false
	self._emitScheduled = false
	self._estimatedTime = 0
	self._showStatus = false
	return self
end

function class2:onChange(callback)
	self._callback = callback
end

function class2:runStarted(aggregatedResults, showStatus)
	self._estimatedTime = not (boolean.toJSBoolean(showStatus) and boolean.toJSBoolean(showStatus.estimatedTime))
		and 0
		or showStatus.estimatedTime

	if boolean.toJSBoolean(showStatus) then
		showStatus = showStatus.showStatus
	end

	self._showStatus = showStatus
	self._interval = setInterval(function()
		return self:_tick()
	end, 1000)

	self._aggregatedResults = aggregatedResults
	self:_debouncedEmit()
end

function class2:runFinished()
	self._done = true

	if boolean.toJSBoolean(self._interval) then
		clearInterval(self._interval)
	end

	self:_emit()
end

function class2:addTestCaseResult(test, testCaseResult)
	table.insert(self._currentTestCases, { test = test, testCaseResult = testCaseResult })

	if boolean.toJSBoolean(self._showStatus) then
		self:_debouncedEmit()
	else
		self:_emit()
	end
end

function class2:testStarted(p, p2)
	self._currentTests:add(p, p2)

	if self._showStatus then
		self:_debouncedEmit()
	else
		self:_emit()
	end
end

function class2:testFinished(p, p2, aggregatedResults)
	local testFilePath = p2.testFilePath
	self._aggregatedResults = aggregatedResults
	self._currentTests:delete(testFilePath)
	self._currentTestCases = array.filter(self._currentTestCases, function(p3): boolean
		local test = p3.test
		return p ~= test.context.config or test.path ~= testFilePath
	end)

	self:_debouncedEmit()
end

function class2:get()
	if boolean.toJSBoolean(self._cache) then
		return self._cache
	end

	if boolean.toJSBoolean(self._done) then
		return { clear = "", content = "" }
	end

	local content = "\n"
	array.forEach(self._currentTests:get(), function(p)
		if boolean.toJSBoolean(p) then
			local config = p.config
			local testPath = p.testPath
			local v2 = v .. (not boolean.toJSBoolean(config.displayName) and "" or ("%s "):format((tostring(printDisplayName(config)))))

			local v3 = len(v2)
			assert(v3 ~= nil)
			content ..= wrapAnsiString(v2 .. trimAndFormatPath(v3, config, testPath, 0), 0) .. "\n"
		end
	end)

	if self._showStatus and boolean.toJSBoolean(self._aggregatedResults) then
		content ..= "\n" .. tostring(getSummary(self._aggregatedResults, {
			currentTestCases = self._currentTestCases,
			estimatedTime = self._estimatedTime,
			roundTime = true,
			width = 0
		}))
	end

	local v2 = utf8.len(content)
	assert(v2 ~= nil)
	local count = 0
	local count2 = 0

	while count < v2 do
		if str.charCodeAt(content, count) == "\n" then
			count2 += 1
		end

		count += 1
	end

	self._cache = { clear = ("\n"):rep(count2), content = content }
	return self._cache
end

function class2:_emit()
	self._cache = nil

	if boolean.toJSBoolean(self._callback) then
		self:_callback()
	end
end

function class2:_debouncedEmit()
	if not boolean.toJSBoolean(self._emitScheduled) then
		self._emitScheduled = true
		setTimeout(function()
			self:_emit()
			self._emitScheduled = false
		end, 100)
	end
end

function class2:_tick()
	self:_debouncedEmit()
end

return { default = class2 }