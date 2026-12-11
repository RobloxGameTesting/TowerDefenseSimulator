local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object

local promise = require(script.Parent:WaitForChild("promise"))

require(script.Parent:WaitForChild("jest-environment"))

local jestfaketimers = require(script.Parent:WaitForChild("jest-fake-timers"))

require(script.Parent:WaitForChild("jest-types"))

require(script.Parent:WaitForChild("jest-fake-timers"))

require(script.Parent:WaitForChild("jest-mock"))

local JestEnvironmentRoblox = {}
JestEnvironmentRoblox.__index = JestEnvironmentRoblox

function JestEnvironmentRoblox.new(p)
	local object2 = setmetatable({}, JestEnvironmentRoblox)

	object2.context = {}
	local global = object.assign(object2.context, p.testEnvironmentOptions)
	object2.global = global
	global.global = global

	object2.fakeTimers = jestfaketimers.new()

	return object2
end

function JestEnvironmentRoblox.getVmContext(p)
	return p.context
end

function JestEnvironmentRoblox.setup(_)
	return promise.resolve()
end

function JestEnvironmentRoblox:teardown()
	return promise.resolve():andThen(function()
		if self.fakeTimers ~= nil then
			self.fakeTimers:dispose()
		end

		self.context = {}
		self.fakeTimers = nil
	end)
end

return JestEnvironmentRoblox