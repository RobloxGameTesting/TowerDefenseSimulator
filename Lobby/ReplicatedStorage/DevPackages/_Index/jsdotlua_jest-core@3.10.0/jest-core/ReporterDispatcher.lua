local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local instanceof = luaupolyfill.instanceof

local promise = require(script.Parent.Parent:WaitForChild("promise"))

require(script.Parent.Parent:WaitForChild("jest-reporters"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-runtime"))

require(script.Parent:WaitForChild("types"))

local class = {}
class.__index = class

function class.new()
	local self = setmetatable({}, class)
	self._reporters = {}
	return self
end

function class:register(p)
	table.insert(self._reporters, p)
end

function class:unregister(callback)
	self._reporters = array.filter(self._reporters, function(p): boolean
		return not instanceof(p, callback)
	end)
end

function class:onTestFileResult(p, p2, p3)
	return promise.resolve():andThen(function()
		for _, reporter in self._reporters do
			if reporter.onTestFileResult == nil then
				if reporter.onTestResult ~= nil then
					promise.resolve(reporter.onTestResult(reporter, p, p2, p3)):expect()
				end
			else
				promise.resolve(reporter.onTestFileResult(reporter, p, p2, p3)):expect()
			end
		end

		p2.coverage = nil
		p2.console = nil
	end)
end

function class:onTestFileStart(p)
	return promise.resolve():andThen(function()
		for _, reporter in self._reporters do
			if reporter.onTestFileStart == nil then
				if reporter.onTestStart ~= nil then
					promise.resolve(reporter.onTestStart(reporter, p)):expect()
				end
			else
				promise.resolve(reporter.onTestFileStart(reporter, p)):expect()
			end
		end
	end)
end

function class:onRunStart(p, p2)
	return promise.resolve():andThen(function()
		for _, reporter in self._reporters do
			if reporter.onRunStart ~= nil then
				promise.resolve(reporter:onRunStart(p, p2)):expect()
			end
		end
	end)
end

function class:onTestCaseResult(p, p2)
	return promise.resolve():andThen(function()
		for _, reporter in self._reporters do
			if reporter.onTestCaseResult ~= nil then
				promise.resolve(reporter.onTestCaseResult(reporter, p, p2)):expect()
			end
		end
	end)
end

function class:onRunComplete(p, p2)
	return promise.resolve():andThen(function()
		for _, reporter in self._reporters do
			if reporter.onRunComplete ~= nil then
				promise.resolve(reporter:onRunComplete(p, p2)):expect()
			end
		end
	end)
end

function class:getErrors()
	return array.reduce(self._reporters, function(p, object)
		local v

		if object.getLastError ~= nil then
			v = object:getLastError()
		end

		if v == nil then
			return p
		end

		return (array.concat(p, v))
	end, {})
end

function class:hasErrors(): boolean
	return #self:getErrors() ~= 0
end

return { default = class }