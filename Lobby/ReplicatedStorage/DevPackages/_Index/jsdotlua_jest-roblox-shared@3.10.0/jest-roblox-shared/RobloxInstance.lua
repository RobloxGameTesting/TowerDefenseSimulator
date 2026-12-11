local RobloxApiDump = require(script.Parent:WaitForChild("RobloxApiDump"))

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object

local expect = require(script.Parent:WaitForChild("expect"))
local equals = expect.equals
local isObjectWithKeys = expect.isObjectWithKeys
local hasPropertyInObject = expect.hasPropertyInObject
local isAsymmetric = expect.isAsymmetric

local RobloxInstance = {}

local function readPropUnsafe(instance, k: string) -- 1 equivalent call inferred from this helper
	return instance[k]
end

local function writePropUnsafe(p, p2: string, p3)
	p[p2] = p3
end

function RobloxInstance.readProp(p, p2: string)
	return pcall(readPropUnsafe, p, p2)
end

function RobloxInstance.writeProp(p, p2: string, p3)
	return pcall(writePropUnsafe, p, p2, p3)
end

local function listPropsUnsafe(className: string)
	local v = RobloxApiDump[className]
	local propertySet = {}

	while v ~= nil do
		for _, property in ipairs(v.Properties) do
			propertySet[property] = true
		end

		v = RobloxApiDump[v.Superclass]
	end

	return propertySet
end

function RobloxInstance.listProps(instance, flag: boolean?)
	local result = listPropsUnsafe(instance.ClassName)

	for k in result do
		local prop, v = RobloxInstance.readProp(instance, k)

		if prop then
			if v == nil then
				v = object.None
			end

			result[k] = v
		else
			result[k] = nil
		end
	end

	if not flag then
		return result
	end

	for k in result do
		local propUnsafe = readPropUnsafe(instance, k) -- inferred equivalent call

		if propUnsafe == nil then
			propUnsafe = object.None
		end

		result[k] = propUnsafe
	end

	return result
end

local listProps = {}
function RobloxInstance.listDefaultProps(p: string)
	local v = listProps[p]

	if v ~= nil then
		return v
	end

	local success, result = pcall(Instance.new, p)

	if not success then
		error("Class type is abstract or not creatable - cannot list defaults")
	end

	local listProps2 = RobloxInstance.listProps(result)
	result:Destroy()

	listProps[p] = listProps2
	return listProps2
end

function RobloxInstance.instanceSubsetEquality(p, p2)
	local function subsetEqualityWithContext(options)
		return function(p3, p4)
			options = options or {}

			if getType(p3) == "Instance" and isObjectWithKeys(p4) then
				return array.every(object.keys(p4), function(p5)
					local v = p4[p5]

					if isObjectWithKeys(v) then
						if options[v] then
							return false
						end

						options[v] = true
					end

					local prop, v2 = RobloxInstance.readProp(p3, p5)
					local v3 = prop and equals(v2, v, { subsetEqualityWithContext(options) })

					options[v] = nil
					return v3
				end)
			end

			return nil
		end
	end

	local v = nil

	local function fn(p3, p4)
		v = v or {}

		if getType(p3) == "Instance" and isObjectWithKeys(p4) then
			return array.every(object.keys(p4), function(p5)
				local v2 = p4[p5]

				if isObjectWithKeys(v2) then
					if v[v2] then
						return false
					end

					v[v2] = true
				end

				local prop, v3 = RobloxInstance.readProp(p3, p5)
				local v4 = prop and equals(v3, v2, { subsetEqualityWithContext(v) })

				v[v2] = nil
				return v4
			end)
		end

		return nil
	end

	if fn then
		return fn(p, p2)
	end

	return fn
end

local class = {}
RobloxInstance.InstanceSubset = class

class.__index = class

function class.new(className, subset)
	table.sort(subset)
	local v = { ClassName = className, subset = subset }

	setmetatable(v, class)
	return v
end

function RobloxInstance.getInstanceSubset(instance, items, options)
	local v = options or {}

	local instanceSubsets = {}
	v[instance] = instanceSubsets

	if equals(instance, items) then
		return items, items
	end

	if typeof(items) ~= "table" or isAsymmetric(items) then
		return instance, items
	end

	local v2 = {}

	for k, item in pairs(items) do
		if typeof(item) ~= "table" then
			v2[k] = item
		end
	end

	for k, item in pairs(items) do
		local prop, v3 = RobloxInstance.readProp(instance, k)

		if not prop then
			continue
		end

		if v[v3] == nil then
			v2[k] = {}

			local instanceSubset, v4 = RobloxInstance.getInstanceSubset(v3, item, v)
			instanceSubsets[k] = instanceSubset
			v2[k] = v4
		else
			error("Circular reference passed into .toMatchInstance(subset)")
		end
	end

	local v3 = instance.ClassName

	if typeof(items) == "table" and rawget(items, "ClassName") then
		v3 = rawget(items, "ClassName")
	end

	return class.new(instance.ClassName, instanceSubsets), (class.new(v3, v2))
end

return RobloxInstance