local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object

local promise = require(script.Parent.Parent:WaitForChild("promise"))

local emittery = require(script.Parent.Parent:WaitForChild("emittery"))
local default = emittery.default

local object2 = setmetatable({}, { __index = default })
object2.__index = object2
function object2.new(p)
	local object3 = setmetatable(default.new(), object2)
	local isWatchMode = p.isWatchMode
	object3.state = { interrupted = false }
	object3._isWatchMode = isWatchMode
	return object3
end

function object2.setState(object3, p)
	return promise.resolve():andThen(function()
		object.assign(object3.state, p)
		object3:emit("change", object3.state):expect()
	end)
end

function object2.isInterrupted(p)
	return p.state.interrupted
end

function object2:isWatchMode()
	return self._isWatchMode
end

return { default = object2 }