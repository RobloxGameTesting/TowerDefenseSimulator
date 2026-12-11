local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local instanceof = luaupolyfill.instanceof
local object = luaupolyfill.Object
local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

local jasmineUtils = require(script.Parent:WaitForChild("jasmineUtils"))
local equals = jasmineUtils.equals

local pathAsArray
local function getPath(result, list)
	if not array.isArray(list) then
		list = pathAsArray(list)
	end

	if not (#list > 0) then
		return { lastTraversedObject = nil, traversedPath = {}, value = result }
	end

	local v = #list == 1
	local item = list[1]

	local success, result2 = pcall(function()
		return result[item]
	end)

	if not success or not v and result2 == nil then
		return { hasEndProp = false, lastTraversedObject = result, traversedPath = {} }
	end

	local v2 = getPath(result2, array.slice(list, 2))

	if v2.lastTraversedObject == nil then
		v2.lastTraversedObject = result
	end

	table.insert(v2.traversedPath, 1, item)

	if v then
		v2.hasEndProp = result2 ~= nil

		if not v2.hasEndProp then
			array.shift(v2.traversedPath)
		end
	end

	return v2
end

local getObjectSubset = jestrobloxshared.expect.getObjectSubset

local iterableEquality = jestrobloxshared.expect.iterableEquality

local subsetEquality = jestrobloxshared.expect.subsetEquality

local function typeEquality(p, p2): nil | boolean
	if p == nil or p2 == nil then
		return nil
	end

	if typeof(p) ~= typeof(p2) then
		return false
	end

	if getmetatable(p) or getmetatable(p2) then
		if
			getmetatable(p)
			and getmetatable(p2)
			and getmetatable(p).__index
			and getmetatable(p2).__index
			and getmetatable(p).__index == getmetatable(p2).__index
		then
			return nil
		end

		return false
	end

	return nil
end

pathAsArray = function(value: string)
	local v = luauregexp("[^.[\\]]+|(?=(?:\\.)(?:\\.|$))")
	local result = {}

	if value:sub(1, 1) == "." then
		table.insert(result, "")
	end

	local v2 = v:exec(value)
	local v3 = value
	local total = 0

	while v2 ~= nil and total < #value do
		local v4 = v2[1]
		local v5 = v2.index + #v4
		local v6 = total + v2.index

		if value:sub(v6 - 1, v6 - 1) == "[" then
			local v7 = tonumber(v4, 10)

			if v7 then
				table.insert(result, v7)
			else
				table.insert(result, v4)
			end
		else
			table.insert(result, v4)
		end

		total += v5

		v3 = v3:sub(v5 + 1)
		v2 = v:exec(v3)
	end

	return result
end

local Utils = {}
Utils.getPath = getPath
Utils.getObjectSubset = getObjectSubset
Utils.iterableEquality = iterableEquality
Utils.subsetEquality = subsetEquality
Utils.typeEquality = typeEquality

function Utils.sparseArrayEquality(p, p2)
	if array.isArray(p) and array.isArray(p2) then
		local keys = object.keys(p)
		local keys2 = object.keys(p2)

		return equals(p, p2, { typeEquality }, true) and equals(keys, keys2)
	end

	return nil
end

function Utils.partition(list, callback)
	local v = { {}, {} }

	for _, item in ipairs(list) do
		table.insert(v[callback(item) and 1 or 2], item)
	end

	return v
end

Utils.pathAsArray = pathAsArray

function Utils.isError(p)
	return instanceof(p, err)
end

function Utils.emptyObject(p): boolean
	return typeof(p) == "table" and #object.keys(p) == 0
end

function Utils.isOneline(value, value2): boolean
	return typeof(value) == "string"
		and typeof(value2) == "string"
		and not (value2:match("[\r\n]") and value:match("[\r\n]"))
end

return Utils