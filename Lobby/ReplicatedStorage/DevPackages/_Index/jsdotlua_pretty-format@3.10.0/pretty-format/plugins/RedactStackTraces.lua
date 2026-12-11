local jestgettype = require(script.Parent.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local jestrobloxshared = require(script.Parent.Parent.Parent:WaitForChild("jest-roblox-shared"))
local redactStackTrace = jestrobloxshared.redactStackTrace

require(script.Parent.Parent:WaitForChild("Types"))

local RedactStackTraces = {}

function RedactStackTraces.serialize(p, p2, p3: string, count: number, p4, callback)
	count += 1
	local kind = getType(p)

	if kind == "string" then
		local clone = table.clone(p2)
		clone.plugins = table.clone(clone.plugins)
		table.remove(clone.plugins, table.find(clone.plugins, RedactStackTraces))
		local v = callback(p, clone, p3, count, p4)

		if p2.redactStackTracesInStrings then
			return (redactStackTrace(v))
		end

		return v
	else
		if kind ~= "error" then
			error("not supported")

			return
		end

		local clone = table.clone(p2)
		clone.plugins = table.clone(clone.plugins)
		table.remove(clone.plugins, table.find(clone.plugins, RedactStackTraces))
		return (redactStackTrace((callback(p, clone, p3, count, p4))))
	end
end

function RedactStackTraces.test(p): boolean
	local kind = getType(p)
	return kind == "error" or kind == "string"
end

return RedactStackTraces