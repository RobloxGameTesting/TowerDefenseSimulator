local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local set = luaupolyfill.Set
local str = luaupolyfill.String

local CollectHandles = {}

local stripAnsi = require(script.Parent:WaitForChild("jsHelpers"):WaitForChild("stripAnsi"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local jestmessageutil = require(script.Parent.Parent:WaitForChild("jest-message-util"))
local formatExecError = jestmessageutil.formatExecError

function CollectHandles.formatHandleErrors(p, p2)
	local v = set.new()

	return array.filter(array.map(p, function(p3)
		return formatExecError(p3, p2, { noStackTrace = false }, nil, true)
	end), function(p3): boolean
		local v2 = stripAnsi(p3)

		local v3 = string.match(v2, "%s+at(.*)")

		if v3 == nil then
			return true
		end

		local trimmed = str.trim((string.sub(v2, (string.find(v2, v3)))))

		if v:has(trimmed) then
			return false
		end

		v:add(trimmed)

		return true
	end)
end

return CollectHandles