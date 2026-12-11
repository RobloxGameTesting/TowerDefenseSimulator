local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local str = luaupolyfill.String

local Validation = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local prettyformat = require(script.Parent.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local isTaggedTemplateLiteral
local isEmptyString
local isEmptyTable
local pluralize

local green = chalk.green
local red = chalk.red

function Validation.validateArrayTable(list)
	if not array.isArray(list) then
		error(err.new("`.each` must be called with an Array or Tagged Template Literal.\n\n" .. ("Instead was called with: %s\n"):format(format(list, {
			maxDepth = 1,
			min = true
		}))))
	end

	if isTaggedTemplateLiteral(list) then
		if isEmptyString(list[1]) then
			error(err.new("Error: `.each` called with an empty Tagged Template Literal of table data.\n"))
		end

		error(err.new("Error: `.each` called with a Tagged Template Literal with no data, remember to interpolate with ${expression} syntax.\n"))
	end

	if isEmptyTable(list) then
		error(err.new("Error: `.each` called with an empty Array of table data.\n"))
	end
end

isTaggedTemplateLiteral = function(list): boolean
	return list.raw ~= nil
end

isEmptyTable = function(list): boolean
	return #list == 0
end

isEmptyString = function(value): boolean
	return typeof(value) == "string" and str.trim(value) == ""
end

function Validation.validateTemplateTableArguments(list, p)
	array.forEach(p, function(list2, p2)
		local v = #list - #list2
		local v2

		if v >= 0 then
			v2 = v
		else
			v2 = v - #list
		end

		if v2 ~= 0 then
			error(err.new(("%s arguments supplied for given headings:\n"):format(v > 0 and "Not enough" or "Too many") .. tostring(green(array.join(list, " | "))) .. "\n\n" .. "Received:\n" .. tostring(red(format(p))) .. "\n\n" .. ("%s %s %s in row %d"):format(
				v > 0 and "Missing" or "Remove",
				red((tostring(v2))),
				pluralize("argument", v2),
				p2
			)))
		end
	end)
end

pluralize = function(p: string, p2: number)
	return p .. (p2 == 1 and "" or "s")
end

function Validation.extractValidTemplateHeadings(value: string)
	local match = value:match("^s*[^%.*]+s*$")
	local v = nil
	local filtered

	if match then
		filtered = array.filter(str.split(match, "\n"), function(p): boolean
			return str.trim(p) ~= ""
		end)
	end

	if filtered and #filtered > 0 then
		local mapped = array.map(str.split(filtered[1], "|"), function(p)
			return str.trim(p)
		end)

		v = array.some(mapped, function(value2): boolean
			return value2:match("%s") ~= nil
		end)
	end

	if match == nil or v then
		error(err.new("Table headings do not conform to expected format:\n\n" .. green("heading1 | headingN") .. "\n\n" .. "Received:\n\n" .. red(format(value))))
	end

	return filtered[1]
end

return Validation