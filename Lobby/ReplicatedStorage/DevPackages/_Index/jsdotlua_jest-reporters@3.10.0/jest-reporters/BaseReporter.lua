local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object

require(script.Parent.Parent:WaitForChild("jest-test-result"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local remove = jestutil.remove

require(script.Parent:WaitForChild("types"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local writeable = jestrobloxshared.Writeable

local class = {}
class.__index = class

function class.new(options)
	local self = setmetatable({}, class)

	self._process = object.assign({}, {
		env = {},
		stdout = writeable.new(),
		stderr = writeable.new()
	}, options or {})

	return self
end

function class:log(p: string)
	self._process.stderr:write(p)
end

function class:onRunStart(_, _)
	remove(self._process.stderr)
end

function class.onTestCaseResult(_, _, _) end

function class.onTestResult(_, _, _, _) end

function class.onTestStart(_, _) end

function class.onRunComplete(_, _, _) end

function class:_setError(err)
	self._error = err
end

function class:getLastError()
	return self._error
end

return { default = class }