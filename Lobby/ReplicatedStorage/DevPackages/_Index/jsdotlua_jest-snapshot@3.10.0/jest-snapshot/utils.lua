local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local dataModelService = jestrobloxshared.getDataModelService("FileSystemService")

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local object = luaupolyfill.Object
local str = luaupolyfill.String

local prettyformat = require(script.Parent.Parent:WaitForChild("pretty-format"))
require(script.Parent:WaitForChild("PrettyFormat"))

local format = prettyformat.format
local plugins = require(script.Parent:WaitForChild("plugins"))
local getSerializers = plugins.getSerializers

require(script.Parent:WaitForChild("types"))

local normalizeNewLines
local deepMerge

local function writeSnapshotVersion(): string
	return "-- Jest Roblox Snapshot v1, http://roblox.github.io/jest-roblox-internal/snapshot-testing"
end

local function isObject(p) -- 1 equivalent call inferred from this helper
	if p then
		if typeof(p) == "table" then
			p = not array.isArray(p)
		else
			p = false
		end
	end

	return p
end

local function serialize(p, value: number?, options)
	return normalizeNewLines(format(p, object.assign({
		escapeRegex = true,
		indent = value or 2,
		plugins = getSerializers(),
		printFunctionName = false
	}, options or {})))
end

local function printBacktickString(p: string) -- 1 equivalent call inferred from this helper
	return "[=[\n" .. p .. "]=]"
end

local ensureDirectoryExists = jestrobloxshared.ensureDirectoryExists

normalizeNewLines = function(value: string)
	local v = string.gsub(value, "\r\n", "\n")
	return (string.gsub(v, "\r", "\n"))
end

local function alphanumsort(list)
	local function padnum(value)
		return ("%03d%s"):format(string.len(value), value)
	end

	table.sort(list, function(a, b): boolean
		return tostring(a):gsub("%d+", padnum) < tostring(b):gsub("%d+", padnum)
	end)

	return list
end

local function deepMergeArray(p, list)
	local result = array.from(p)

	for i, item in ipairs(list) do
		local v = result[i]

		if array.isArray(p[i]) then
			result[i] = deepMergeArray(p[i], item)
		else
			if v then
				if typeof(v) == "table" then
					v = not array.isArray(v)
				else
					v = false
				end
			end

			if v then
				result[i] = deepMerge(p[i], item)
			else
				result[i] = item
			end
		end
	end

	return result
end

deepMerge = function(p, items)
	local v

	if p then
		if typeof(p) == "table" then
			v = not array.isArray(p)
		else
			v = false
		end
	else
		v = p
	end

	if v then
		local v2

		if items then
			if typeof(items) == "table" then
				v2 = not array.isArray(items)
			else
				v2 = false
			end
		else
			v2 = items
		end

		if v2 then
			local clone = table.clone(p)

			for k, _ in pairs(items) do
				if isObject(items[k]) and not items[k]["$$typeof"] then -- inferred equivalent call
					if p[k] then
						clone[k] = deepMerge(p[k], items[k])
					else
						object.assign(clone, { [k] = items[k] })
					end
				elseif array.isArray(items[k]) then
					clone[k] = deepMergeArray(p[k], items[k])
				else
					object.assign(clone, { [k] = items[k] })
				end
			end

			return clone
		end
	end

	if array.isArray(p) and array.isArray(items) then
		return (deepMergeArray(p, items))
	end

	return p
end

local Utils = {}

function Utils.testNameToKey(p: string, p2: number)
	return p .. " " .. p2
end

function Utils.keyToTestName(value: string)
	if not value:match(" %d+$") then
		error(err("Snapshot keys must end with a number."))
	end

	return value:gsub(" %d+$", "")
end

function Utils.getSnapshotData(moduleScript, p: string)
	local v = {}

	pcall(function()
		local module = require(moduleScript)
		v = module
	end)

	if p ~= "all" then
	end

	return { data = v, dirty = false }
end

function Utils.addExtraLineBreaks(value: string)
	if value:match("\n") then
		return "\n" .. value .. "\n"
	end

	return value
end

function Utils.removeExtraLineBreaks(value: string)
	if value:len() > 2 and str.startsWith(value, "\n") and str.endsWith(value, "\n") then
		return value:sub(2, -2)
	end

	return value
end

Utils.serialize = serialize

function Utils.minify(p)
	return format(p, {
		escapeRegex = true,
		min = true,
		plugins = getSerializers(),
		printFunctionName = false
	})
end

function Utils.deserializeString(value: string)
	local v = string.sub(value, 2, -2)
	local v2 = string.gsub(v, "\\\\", "\\")
	return (string.gsub(v2, "\\\"", "\""))
end

function Utils.escapeBacktickString(p: string)
	return p
end

function Utils.saveSnapshotFile(p, p2: string)
	local keys = object.keys(p)

	local function padnum(value)
		return ("%03d%s"):format(string.len(value), value)
	end

	table.sort(keys, function(a, b): boolean
		return tostring(a):gsub("%d+", padnum) < tostring(b):gsub("%d+", padnum)
	end)

	local v = {
		"-- Jest Roblox Snapshot v1, http://roblox.github.io/jest-roblox-internal/snapshot-testing",
		"local exports = {}"
	}

	for _, key in ipairs(keys) do
		table.insert(v, "exports[ [=[" .. key .. "]=] ] = " .. printBacktickString(normalizeNewLines(p[key])) .. "\n") -- inferred equivalent call
	end

	table.insert(v, "return exports")

	if not dataModelService then
		error(err("Attempting to save snapshots in an environment where FileSystemService is inaccessible."))
	end

	ensureDirectoryExists(p2)
	dataModelService:WriteFile(p2, table.concat(v, "\n") .. "\n")
end

Utils.deepMerge = deepMerge
return Utils