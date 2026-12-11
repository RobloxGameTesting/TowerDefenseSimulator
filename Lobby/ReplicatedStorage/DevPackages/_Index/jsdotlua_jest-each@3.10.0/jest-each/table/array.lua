local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local luauregexp = require(script.Parent.Parent.Parent:WaitForChild("luau-regexp"))

local format = require(script.Parent:WaitForChild("format"))

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local prettyformat = require(script.Parent.Parent.Parent:WaitForChild("pretty-format"))
local format2 = prettyformat.format

local interpolation = require(script.Parent:WaitForChild("interpolation"))

local interpolateVariables = interpolation.interpolateVariables

local v = luauregexp("%[sdifjoOp]")

local isTemplates
local normaliseTable
local formatTitle
local interpolateEscapedPlaceholders
local isTable
local colToRow
local normalisePlaceholderValue
local getMatchingPlaceholders
local interpolatePrettyPlaceholder
local interpolateTitleIndex

local function array2(p: string, p2)
	if isTemplates(p, p2) then
		return array.map(p2, function(p3, p4)
			return {
				arguments = { p3 },
				title = interpolateVariables(p, p3, p4):gsub("%%%%", "%%")
			}
		end)
	end

	return array.map(normaliseTable(p2), function(p3, p4)
		return {
			arguments = array.map(p3, function(p5)
				return p5
			end),
			title = formatTitle(p, p3, p4)
		}
	end)
end

isTemplates = function(p: string, p2)
	return not v:test(interpolateEscapedPlaceholders(p)) and not isTable(p2) and array.every(p2, function(p3): boolean
		return p3 ~= nil and typeof(p3) == "table"
	end)
end

normaliseTable = function(p)
	if isTable(p) then
		return p
	end

	return (array.map(p, colToRow))
end

isTable = function(p)
	return array.every(p, array.isArray)
end

colToRow = function(p)
	return { p }
end

formatTitle = function(p: string, p2, p3: number)
	return array.reduce(p2, function(p4, p5)
		local v2 = getMatchingPlaceholders(p4)[1]
		local v3 = normalisePlaceholderValue(p5)

		if not boolean.toJSBoolean(v2) then
			return p4
		end

		if v2 == "%p" then
			return interpolatePrettyPlaceholder(p4, v3)
		end

		return format(p4, v3)
	end, interpolateTitleIndex(interpolateEscapedPlaceholders(p), p3)):gsub("@@__JEST_EACH_PLACEHOLDER_ESCAPE__@@", "%%")
end

normalisePlaceholderValue = function(value)
	if typeof(value) == "string" then
		return (value:gsub("%%", "@@__JEST_EACH_PLACEHOLDER_ESCAPE__@@"))
	end

	return value
end

getMatchingPlaceholders = function(value: string)
	local v2 = nil

	for k in value:gmatch("%%[sdifjoOp#]") do
		v2 = v2 == nil and {} or v2

		table.insert(v2, k)
	end

	return v2 or {}
end

interpolateEscapedPlaceholders = function(value: string)
	return (value:gsub("%%%%", "@@__JEST_EACH_PLACEHOLDER_ESCAPE__@@"))
end

interpolateTitleIndex = function(value: string, p: number)
	return (value:gsub("%%#", tostring(p), 1))
end

interpolatePrettyPlaceholder = function(value: string, p)
	return (value:gsub("%%p", format2(p, { maxDepth = 1, min = true }), 1))
end

return { default = array2 }