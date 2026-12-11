local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error
local object = luaupolyfill.Object
local extends = luaupolyfill.extends
local isNaN = luaupolyfill.Number.isNaN

local Collections = require(script:WaitForChild("Collections"))
local printTableEntries = Collections.printTableEntries
local printMapEntries = Collections.printMapEntries
local printListItems = Collections.printListItems

local AsymmetricMatcher = require(script:WaitForChild("plugins"):WaitForChild("AsymmetricMatcher"))
local ConvertAnsi = require(script:WaitForChild("plugins"):WaitForChild("ConvertAnsi"))
local RobloxInstance = require(script:WaitForChild("plugins"):WaitForChild("RobloxInstance"))
local ReactElement = require(script:WaitForChild("plugins"):WaitForChild("ReactElement"))
local ReactTestComponent = require(script:WaitForChild("plugins"):WaitForChild("ReactTestComponent"))
local RedactStackTraces = require(script:WaitForChild("plugins"):WaitForChild("RedactStackTraces"))

local jestgettype = require(script.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local isRobloxBuiltin = jestgettype.isRobloxBuiltin

require(script:WaitForChild("Types"))

local v = extends(err, "PrettyFormatPluginError", function(p, message)
	p.name = "PrettyFormatPluginError"
	p.message = message
end)

local printer
local createIndent

local function printNumber(p: number)
	if isNaN(p) then
		return "nan"
	end

	return (tostring(p))
end

local function printFunction(p, flag: boolean)
	if not flag then
		return "[Function]"
	end

	local v2 = debug.info(p, "n")
	return "[Function " .. ((v2 == nil or v2 == "") and "anonymous" or v2) .. "]"
end

local function printSymbol(p)
	return (tostring(p))
end

local function printError(p)
	return "[" .. tostring(p) .. "]"
end

local function printBasicValue(value, printFunctionName: boolean, escapeRegex: boolean, escapeString: boolean)
	local kind = getType(value)

	if kind == "boolean" or kind == "nil" then
		return (tostring(value))
	end

	if kind == "number" then
		if isNaN(value) then
			return "nan"
		end

		return (tostring(value))
	elseif kind == "string" then
		if escapeString then
			return "\"" .. value:gsub("\\", "\\\\"):gsub("\"", "\\\"") .. "\""
		end

		return "\"" .. value .. "\""
	elseif kind == "function" then
		if not printFunctionName then
			return "[Function]"
		end

		local v2 = debug.info(value, "n")
		return "[Function " .. ((v2 == nil or v2 == "") and "anonymous" or v2) .. "]"
	else
		if kind == "symbol" then
			return (tostring(value))
		elseif kind == "DateTime" then
			return string.sub(value:ToIsoDate(), 1, -2) .. "." .. string.format("%03d", value:ToUniversalTime().Millisecond) .. "Z"
		elseif kind == "error" then
			return "[" .. tostring(value) .. "]"
		end

		if kind == "regexp" then
			local v2 = tostring(value)

			if escapeRegex then
				return (v2:gsub("[\\%^%$%*%+%?%.%(%)|%[%]{}]", "\\%1"))
			end

			return v2
		end

		if kind == "Instance" then
			return value.ClassName
		end

		if isRobloxBuiltin(value) then
			return string.format("%s(%s)", kind, (tostring(value)))
		end

		if kind == "userdata" then
			return (tostring(value))
		end

		return nil
	end
end

local function is_array(list): boolean
	if type(list) ~= "table" then
		return false
	end

	if #list > 0 then
		return true
	end

	for _, _ in pairs(list) do
		return false
	end

	return true
end

local function printComplexValue(p, data, p2: string, p3: number, list, flag: boolean?)
	if table.find(list, p) ~= nil then
		return "[Circular]"
	end

	local v2 = { unpack(list) }
	table.insert(v2, p)

	local v3 = p3 + 1
	local v4 = data.maxDepth < v3
	local min = data.min

	if data.callToJSON and not v4 and p.toJSON and typeof(p.toJSON) == "function" and not flag then
		return printer(p.toJSON(), data, p2, v3, v2, true)
	end

	if v4 then
		return if getType(p) == "set" then "[Set]" else "[Table]"
	else
		local v5 = min and "" or data.printBasicPrototype and "Table " or ""
		local flag2

		if type(p) == "table" then
			if #p > 0 then
				flag2 = true
			else
				local flag3 = true

				for _, _ in pairs(p) do
					flag2 = false
					flag3 = false
					break
				end

				if flag3 then
					flag2 = true
				end
			end
		else
			flag2 = false
		end

		if flag2 then
			return v5 .. "{" .. printListItems(p, data, p2, v3, v2, printer) .. "}"
		end

		if getType(p) == "set" then
			if v4 then
				return "[Set]"
			end

			return "Set {" .. printListItems(p._array, data, p2, v3, v2, printer) .. "}"
		end

		if getType(p) ~= "map" then
			return v5 .. "{" .. printTableEntries(p, data, p2, v3, v2, printer) .. "}"
		end

		if v4 then
			return "[Map]"
		end

		return "Map {" .. printMapEntries(p._map, data, p2, v3, v2, printer) .. "}"
	end
end

local function isNewPlugin(p): boolean
	return p.serialize ~= nil
end

function printPlugin(p, p2, data, p3: string, p4: number, p5)
	local v2 = nil

	local success, result = pcall(function()
		if p.serialize ~= nil then
			v2 = p.serialize(p2, data, p3, p4, p5, printer)
		else
			v2 = p.print(p2, function(p6)
				return printer(p6, data, p3, p4, p5)
			end, function(value)
				local v3 = p3 .. data.indent
				return v3 .. value:gsub("\n", "\n" .. v3)
			end, { edgeSpacing = data.spacingOuter, min = data.min, spacing = data.spacingInner }, data.colors)
		end
	end)

	if not success then
		if typeof(result) == "table" and result.name == "PrettyFormatPluginError" then
			error(result)
		end

		error(v(result))
	end

	if typeof(v2) ~= "string" then
		error(err(string.format(
			"pretty-format: Plugin must return type \"string\" but instead returned \"%s\".",
			(typeof(v2))
		)))
	end

	return v2
end

local function findPlugin(plugins, p)
	for _, item in ipairs(plugins) do
		local success, result = pcall(item.test, p)

		if success then
			if result then
				return item
			end
		else
			error(v(result))
		end
	end

	return nil
end

printer = function(p, data, p2: string, p3: number, p4, flag: boolean?)
	local Plugin = findPlugin(data.plugins, p)

	if Plugin ~= nil then
		return printPlugin(Plugin, p, data, p2, p3, p4)
	end

	local v2 = printBasicValue(p, data.printFunctionName, data.escapeRegex, data.escapeString)

	if v2 == nil then
		return printComplexValue(p, data, p2, p3, p4, flag)
	end

	return v2
end

local v2 = {
	callToJSON = true,
	compareKeys = object.None,
	escapeRegex = false,
	escapeString = true,
	highlight = false,
	indent = 2,
	maxDepth = 1e999,
	maxWidth = 1e999,
	min = false,
	plugins = {},
	printBasicPrototype = true,
	printInstanceDefaults = true,
	printFunctionName = true,
	redactStackTracesInStrings = false,
	theme = nil
}

local function validateOptions(data)
	for k, _ in pairs(data) do
		if v2[k] == nil then
			error(err(string.format("pretty-format: Unknown option \"%s\".", (tostring(k)))))
		end
	end

	if data.min and data.indent ~= nil and data.indent ~= 0 then
		error(err("pretty-format: Options \"min\" and \"indent\" cannot be used together."))
	end
end

local function getOption(p, p2)
	if p and p[p2] ~= nil then
		return p[p2]
	end

	return v2[p2]
end

local function getIndent(p)
	if p and p.min then
		return ""
	end

	local indent = v2.indent

	if p and p.indent ~= nil then
		indent = p.indent
	end

	return createIndent(indent)
end

local function getSpacingInner(p): string
	return if p and p.min then " " else "\n"
end

local function getSpacingOuter(p): string
	return if p and p.min then "" else "\n"
end

local function getConfig(data)
	local callToJSON

	if data and data.callToJSON ~= nil then
		callToJSON = data.callToJSON
	else
		callToJSON = v2.callToJSON
	end

	local compareKeys

	if data == nil or typeof(data.compareKeys) ~= "function" then
		compareKeys = v2.compareKeys
	else
		compareKeys = data.compareKeys
	end

	local escapeRegex

	if data and data.escapeRegex ~= nil then
		escapeRegex = data.escapeRegex
	else
		escapeRegex = v2.escapeRegex
	end

	local escapeString

	if data and data.escapeString ~= nil then
		escapeString = data.escapeString
	else
		escapeString = v2.escapeString
	end

	local indent2

	if data and data.min then
		indent2 = ""
	else
		local indent = v2.indent

		if data and data.indent ~= nil then
			indent = data.indent
		end

		indent2 = createIndent(indent)
	end

	local maxDepth

	if data and data.maxDepth ~= nil then
		maxDepth = data.maxDepth
	else
		maxDepth = v2.maxDepth
	end

	local maxWidth

	if data and data.maxWidth ~= nil then
		maxWidth = data.maxWidth
	else
		maxWidth = v2.maxWidth
	end

	local min = if data and data.min ~= nil then data.min else v2.min
	local plugins

	if data and data.plugins ~= nil then
		plugins = data.plugins
	else
		plugins = v2.plugins
	end

	local config = {
		callToJSON = callToJSON,
		colors = nil,
		compareKeys = compareKeys,
		escapeRegex = escapeRegex,
		escapeString = escapeString,
		indent = indent2,
		maxDepth = maxDepth,
		maxWidth = maxWidth,
		min = min,
		plugins = plugins,
		printBasicPrototype = data == nil or data.printBasicPrototype == nil or data.printBasicPrototype,
		printInstanceDefaults = 0,
		redactStackTracesInStrings = 0,
		printFunctionName = 0,
		spacingInner = 0,
		spacingOuter = 0
	}
	local printInstanceDefaults

	if data and data.printInstanceDefaults ~= nil then
		printInstanceDefaults = data.printInstanceDefaults
	else
		printInstanceDefaults = v2.printInstanceDefaults
	end

	config.printInstanceDefaults = printInstanceDefaults
	local redactStackTracesInStrings

	if data and data.redactStackTracesInStrings ~= nil then
		redactStackTracesInStrings = data.redactStackTracesInStrings
	else
		redactStackTracesInStrings = v2.redactStackTracesInStrings
	end

	config.redactStackTracesInStrings = redactStackTracesInStrings
	local printFunctionName

	if data and data.printFunctionName ~= nil then
		printFunctionName = data.printFunctionName
	else
		printFunctionName = v2.printFunctionName
	end

	config.printFunctionName = printFunctionName
	config.spacingInner = data and data.min and " " or "\n"
	config.spacingOuter = data and data.min and "" or "\n"
	return config
end

createIndent = function(indent: number)
	return string.rep(" ", indent)
end

local function format(p, data)
	if data then
		validateOptions(data)

		if data.plugins then
			local Plugin = findPlugin(data.plugins, p)

			if Plugin ~= nil then
				return printPlugin(Plugin, p, getConfig(data), "", 0, {})
			end
		end
	end

	local printFunctionName

	if data and data.printFunctionName ~= nil then
		printFunctionName = data.printFunctionName
	else
		printFunctionName = v2.printFunctionName
	end

	local escapeRegex

	if data and data.escapeRegex ~= nil then
		escapeRegex = data.escapeRegex
	else
		escapeRegex = v2.escapeRegex
	end

	local v3

	if data and data.escapeString ~= nil then
		v3 = data.escapeString
	else
		v3 = v2.escapeString
	end

	local v4 = printBasicValue(p, printFunctionName, escapeRegex, v3)

	if v4 == nil then
		return printComplexValue(p, getConfig(data), "", 0, {}, nil)
	end

	return v4
end

local plugins = {
	AsymmetricMatcher = AsymmetricMatcher,
	ConvertAnsi = ConvertAnsi,
	ReactElement = ReactElement,
	ReactTestComponent = ReactTestComponent,
	RobloxInstance = RobloxInstance,
	RedactStackTraces = RedactStackTraces
}

setmetatable(plugins, {
	__index = function(_, p)
		error(err.new("Can't find pretty-format plugin: " .. p))
	end
})

return { format = format, default = format, plugins = plugins, DEFAULT_OPTIONS = v2 }