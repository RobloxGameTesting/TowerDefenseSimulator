local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object
local str = luaupolyfill.String

local nilPlaceholder = require(script.Parent:WaitForChild("nilPlaceholder"))

local Bind = {}

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local errorWithStack = jestutil.ErrorWithStack
local convertDescriptorToString = jestutil.convertDescriptorToString

local array2 = require(script.Parent:WaitForChild("table"):WaitForChild("array"))
local default = array2.default
local template = require(script.Parent:WaitForChild("table"):WaitForChild("template"))
local default2 = template.default
local validation = require(script.Parent:WaitForChild("validation"))
local extractValidTemplateHeadings = validation.extractValidTemplateHeadings
local validateArrayTable = validation.validateArrayTable
local validateTemplateTableArguments = validation.validateTemplateTableArguments

local function fn()
	error("Method unavailable")
end

local isArrayTable
local buildArrayTests
local buildTemplateTests
local getHeadingKeys
local applyArguments

function Bind.default(p, flag: boolean?)
	local v = flag == nil or flag
	local v2 = p or fn
	return function(p2, ...)
		local v3 = select("#", ...) > 0 and { ... } or {}
		local function eachBind(p3: string, p4, p5: number?)
			local v4 = convertDescriptorToString(p3)

			local success, result = pcall(function()
				local v5

				if isArrayTable(v3) then
					v5 = buildArrayTests(v4, p2)
				else
					v5 = buildTemplateTests(v4, p2, v3)
				end

				return (array.forEach(v5, function(p6)
					return v2(p6.title, applyArguments(v, p6.arguments, p4), p5)
				end))
			end)

			if success then
				return result
			end

			local v5 = errorWithStack.new(result.message, eachBind)
			return v2(v4, function()
				error(v5)
			end)
		end

		return eachBind
	end
end

isArrayTable = function(list): boolean
	return #list == 0
end

buildArrayTests = function(p: string, p2)
	validateArrayTable(p2)
	return default(p, p2)
end

buildTemplateTests = function(p: string, list, p2)
	if array.isArray(list) then
		list = list[1]
	end

	local v = getHeadingKeys(list)

	validateTemplateTableArguments(v, p2)
	return default2(p, v, p2)
end

getHeadingKeys = function(list: string)
	return str.split(extractValidTemplateHeadings(list):gsub("%s+", ""), "|")
end

applyArguments = function(flag: boolean, arguments, callback)
	local v = typeof(callback) ~= "function" and 0 or debug.info(callback, "a")
	local function replaceNilPlaceholders(p)
		if p == nilPlaceholder then
			return nil
		end

		if array.isArray(p) then
			return array.map(p, function(p2)
				return replaceNilPlaceholders(p2)
			end)
		end

		if typeof(p) ~= "table" then
			return p
		end

		array.forEach(object.keys(p), function(p2)
			p[p2] = replaceNilPlaceholders(p[p2])
		end)
		return p
	end

	local function unpackTable(list, p: number?, ...)
		local v2 = p == nil and #list or p

		if v2 == 0 then
			return ...
		end

		return unpackTable(list, v2 - 1, replaceNilPlaceholders(list[v2]), ...)
	end

	if flag and #arguments < v then
		return function(p)
			return callback(unpackTable(arguments), p)
		end
	end

	return function()
		return callback(unpackTable(arguments))
	end
end

return Bind