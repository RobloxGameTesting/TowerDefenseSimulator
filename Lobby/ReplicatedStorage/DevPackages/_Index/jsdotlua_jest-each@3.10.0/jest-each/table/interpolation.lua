local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local object = luaupolyfill.Object
local str = luaupolyfill.String

local jestgettype = require(script.Parent.Parent.Parent:WaitForChild("jest-get-type"))
local isPrimitive = jestgettype.isPrimitive

local prettyformat = require(script.Parent.Parent.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local getMatchingKeyPaths
local replaceKeyPathWithValue
local getPath
local Interpolation = {}

function Interpolation.interpolateVariables(p: string, p2, p3: number)
	return array.reduce(array.reduce(object.keys(p2), getMatchingKeyPaths(p), {}), replaceKeyPathWithValue(p2), p):gsub(
		"%$#",
		tostring(p3),
		1
	):gsub(
		"%%#",
		tostring(p3),
		1
	)
end

getMatchingKeyPaths = function(value: string)
	return function(p, p2: string)
		local concat = array.concat

		local v = {}

		for k in value:gmatch(("%%$%s[%%.%%w]*"):format(p2)) do
			table.insert(v, k)
		end

		return concat(p, v)
	end
end

replaceKeyPathWithValue = function(p)
	return function(value: string, value2: string)
		local v = value2:gsub("%$", "", 1)
		local parts = str.split(v, ".")
		local v2 = getPath(p, parts)

		if isPrimitive(v2) then
			return value:gsub(value2, tostring(v2), 1)
		end

		return value:gsub(value2, format(v2, { maxDepth = 1, min = true }), 1)
	end
end

getPath = function(p, parts)
	local v = table.unpack(parts, 1, 1)
	local v2 = #parts > 1 and { table.unpack(parts, 2) } or {}

	if boolean.toJSBoolean(v) and p[v] ~= nil then
		return getPath(p[v], v2)
	end

	return p
end

Interpolation.getPath = getPath

return Interpolation