local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local JasmineUtils = {}
JasmineUtils.equals = jestrobloxshared.expect.equals

JasmineUtils.isA = jestrobloxshared.expect.isA

function JasmineUtils.fnNameFor(_): string
	return "[Function]"
end

function JasmineUtils.isUndefined(p): boolean
	return p == nil
end

function JasmineUtils.getPrototype(p)
	if getmetatable(p) == nil then
		return nil
	end

	return getmetatable(p).__index
end

function JasmineUtils.hasProperty(p, p2: string)
	if not p then
		return false
	end

	local success, result = pcall(function()
		return p[p2]
	end)

	if success then
		return result ~= nil
	end

	error(result)
end

return JasmineUtils